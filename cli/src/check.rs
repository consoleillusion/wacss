// Checks a site before it is built. The rules come from the book: the shape of a site file
// (the site as data), and each component's schema, whose arguments are a JSON Schema. Every
// problem is reported with where it is in the file; none is fixed or guessed at.
use serde_json::{json, Map, Value};
use std::collections::HashMap;

use crate::assets;

/// Each component's arguments, as a JSON Schema validator, by title.
pub struct Schemas {
    validators: HashMap<String, jsonschema::Validator>,
    /// Each component's arguments, by title, as its schema declares them.
    arguments: HashMap<String, Map<String, Value>>,
    /// The arguments whose type is a function, by title: they cannot be written in JSON.
    functions: HashMap<String, Vec<String>>,
}

impl Schemas {
    /// Build a validator for every component the binary carries.
    pub fn load() -> Schemas {
        let tokens: Value = serde_json::from_str(assets::TOKENS).expect("the embedded tokens.json is valid JSON");
        let mut validators = HashMap::new();
        let mut functions = HashMap::new();
        let mut declared = HashMap::new();
        for (title, component) in tokens["components"].as_object().expect("tokens.json has components") {
            let mut arguments = component.get("arguments").and_then(Value::as_object).cloned().unwrap_or_default();
            let callbacks: Vec<String> =
                arguments.iter().filter(|(_, a)| a["type"] == "function").map(|(k, _)| k.clone()).collect();
            for k in &callbacks {
                arguments.remove(k);
            }
            functions.insert(title.clone(), callbacks);
            declared.insert(title.clone(), arguments.clone());
            let schema = json!({
                "type": "object",
                "properties": arguments,
                "required": component.get("required").cloned().unwrap_or(json!([])),
            });
            let validator = jsonschema::validator_for(&schema)
                .unwrap_or_else(|e| panic!("the schema of {title} is not a valid JSON Schema: {e}"));
            validators.insert(title.clone(), validator);
        }
        Schemas { validators, arguments: declared, functions }
    }

    /// Every component's title, in name order.
    pub fn titles(&self) -> Vec<&String> {
        let mut titles: Vec<&String> = self.validators.keys().collect();
        titles.sort();
        titles
    }
}

/// Where a value is in the site file, written as a path into it.
fn at(path: &str, key: &str) -> String {
    format!("{path}.{key}")
}

fn index(path: &str, i: usize) -> String {
    format!("{path}[{i}]")
}

/// Report every field the book does not define for this part of the file.
fn unknown_fields(object: &Map<String, Value>, allowed: &[&str], path: &str, errors: &mut Vec<String>) {
    for key in object.keys() {
        if !allowed.contains(&key.as_str()) {
            errors.push(format!("{path}: unknown field \"{key}\"; the fields are {}", allowed.join(", ")));
        }
    }
}

/// Check one component given as data: its title names a component, its data meets that
/// component's schema, and its children and every component given as data inside it are
/// themselves items. A strict item, one in a page or a children list, may have no other fields;
/// one inside another component's data may, as a FilterGrid item's label and tags.
fn check_item(item: &Value, path: &str, strict: bool, schemas: &Schemas, errors: &mut Vec<String>) {
    let Some(object) = item.as_object() else {
        errors.push(format!("{path}: an item is an object, {{ component, data, children }}"));
        return;
    };
    if strict {
        unknown_fields(object, &["component", "data", "children"], path, errors);
    }
    let title = match object.get("component") {
        Some(Value::String(title)) => title,
        _ => {
            errors.push(format!("{path}.component: the title of a component is required"));
            return;
        }
    };
    let Some(validator) = schemas.validators.get(title) else {
        errors.push(format!("{path}.component: there is no component named \"{title}\""));
        return;
    };
    match object.get("data") {
        None => {
            if let Err(e) = validator.validate(&json!({})) {
                errors.push(format!("{path}.data: {title}: {e}"));
            }
        }
        Some(data @ Value::Object(fields)) => {
            for key in &schemas.functions[title] {
                if fields.contains_key(key) {
                    errors.push(format!("{path}.data.{key}: {title}: {key} is a function, which a site file cannot give"));
                }
            }
            for e in validator.iter_errors(data) {
                let place = e.instance_path.to_string().replace('/', ".");
                errors.push(format!("{}{place}: {title}: {e}", at(path, "data")));
            }
            // Components given as data in the arguments that take them, such as a Card's figure.
            for (key, value) in fields {
                if let Some(argument) = schemas.arguments[title].get(key) {
                    check_nested(value, argument, &at(&at(path, "data"), key), schemas, errors);
                }
            }
        }
        Some(_) => errors.push(format!("{path}.data: {title}: data is an object of the component's arguments")),
    }
    match object.get("children") {
        None => {}
        Some(Value::Array(children)) => {
            for (i, child) in children.iter().enumerate() {
                check_item(child, &index(&at(path, "children"), i), true, schemas, errors);
            }
        }
        Some(_) => errors.push(format!("{path}.children: children is a list of items")),
    }
}

/// Whether an argument's schema takes another component, given as data: an object whose
/// properties include component.
fn is_child(schema: &Value) -> bool {
    schema["properties"].get("component").is_some()
}

/// Check every component given as data within an argument's value, where the argument's schema
/// declares one: the argument itself, the items of a list, or the properties of an object.
fn check_nested(value: &Value, schema: &Value, path: &str, schemas: &Schemas, errors: &mut Vec<String>) {
    if is_child(schema) {
        if value.is_object() {
            check_item(value, path, false, schemas, errors);
        }
        return;
    }
    if let (Value::Array(values), Some(items)) = (value, schema.get("items")) {
        for (i, v) in values.iter().enumerate() {
            check_nested(v, items, &index(path, i), schemas, errors);
        }
    }
    if let (Value::Object(object), Some(Value::Object(properties))) = (value, schema.get("properties")) {
        for (key, v) in object {
            if let Some(p) = properties.get(key) {
                check_nested(v, p, &at(path, key), schemas, errors);
            }
        }
    }
}

/// A page's path: absolute, without a trailing slash except for the root.
fn check_path(path: &str, place: &str, errors: &mut Vec<String>) -> bool {
    let ok = path.starts_with('/') && (path == "/" || !path.ends_with('/')) && !path.contains("//")
        && !path.split('/').any(|segment| segment == "." || segment == "..");
    if !ok {
        errors.push(format!("{place}: \"{path}\" is not a page path; a path starts with / and has no trailing /, . or .."));
    }
    ok
}

/// Every problem with a site file, or none.
pub fn check(site: &Value, schemas: &Schemas) -> Vec<String> {
    let mut errors = Vec::new();
    let Some(root) = site.as_object() else {
        return vec!["the site is an object, { lang, pages, redirects }".into()];
    };
    unknown_fields(root, &["lang", "pages", "redirects"], "site", &mut errors);
    if !matches!(root.get("lang"), Some(Value::String(lang)) if !lang.is_empty()) {
        errors.push("site.lang: the language of every page, such as \"en\", is required".into());
    }
    match root.get("pages") {
        Some(Value::Object(pages)) if !pages.is_empty() => {
            for (path, page) in pages {
                let place = format!("site.pages[\"{path}\"]");
                check_path(path, &place, &mut errors);
                let Some(fields) = page.as_object() else {
                    errors.push(format!("{place}: a page is an object, {{ title, description, items }}"));
                    continue;
                };
                unknown_fields(fields, &["title", "description", "items"], &place, &mut errors);
                if !matches!(fields.get("title"), Some(Value::String(_))) {
                    errors.push(format!("{place}.title: the page's title is required"));
                }
                if !matches!(fields.get("description"), None | Some(Value::String(_))) {
                    errors.push(format!("{place}.description: a description is text"));
                }
                match fields.get("items") {
                    Some(Value::Array(items)) => {
                        for (i, item) in items.iter().enumerate() {
                            check_item(item, &index(&at(&place, "items"), i), true, schemas, &mut errors);
                        }
                    }
                    _ => errors.push(format!("{place}.items: the page's items, a list, are required")),
                }
            }
        }
        _ => errors.push("site.pages: at least one page, keyed by its path, is required".into()),
    }
    match root.get("redirects") {
        None => {}
        Some(Value::Object(redirects)) => {
            for (from, to) in redirects {
                let place = format!("site.redirects[\"{from}\"]");
                check_path(from, &place, &mut errors);
                if root["pages"].get(from).is_some() {
                    errors.push(format!("{place}: \"{from}\" is also a page"));
                }
                if !matches!(to, Value::String(_)) {
                    errors.push(format!("{place}: a redirect's target is a path or an address"));
                }
            }
        }
        Some(_) => errors.push("site.redirects: redirects is an object from a path to where it leads".into()),
    }
    errors
}
