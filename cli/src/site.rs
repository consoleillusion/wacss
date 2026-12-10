// Builds a site: every page drawn and wrapped in its document, each redirect as a page that leads
// on, and wacss's own files under /wacss/: the stylesheet, its fonts, tokens.json, and the browser
// code the pages use. The result is a map from each file's path to its contents.
use serde_json::Value;
use std::collections::{BTreeMap, BTreeSet};

use crate::assets;
use crate::render::{Drawn, Renderer};

pub type Files = BTreeMap<String, Vec<u8>>;

/// Text with the characters that mean something in html written as references.
fn escape(text: &str) -> String {
    text.replace('&', "&amp;").replace('<', "&lt;").replace('>', "&gt;").replace('"', "&quot;")
}

/// The file a page's path is written to: its folder's index.html.
fn file_for(path: &str) -> String {
    let folder = path.trim_matches('/');
    if folder.is_empty() { "index.html".into() } else { format!("{folder}/index.html") }
}

/// A file of the browser code, by its path inside it.
fn client(path: &str) -> Option<&'static [u8]> {
    assets::CLIENT.get_file(path).map(|f| f.contents())
}

/// The files a module uses, by their paths in the browser code: every quoted relative path in its
/// text, resolved against its folder. These are the modules it imports and the files it loads from
/// beside itself, such as Globe's relief.webp; a path that names no file is left out when written.
fn imports(path: &str, text: &str) -> Vec<String> {
    let folder: Vec<&str> = path.split('/').collect::<Vec<_>>()[..path.split('/').count() - 1].to_vec();
    let bytes = text.as_bytes();
    let mut found = Vec::new();
    for (i, &quote) in bytes.iter().enumerate() {
        if !matches!(quote, b'"' | b'\'' | b'`') {
            continue;
        }
        let rest = &text[i + 1..];
        if !(rest.starts_with("./") || rest.starts_with("../")) {
            continue;
        }
        let Some(end) = rest.find(quote as char) else { continue };
        let piece = &rest[..end];
        if !piece.contains('.') || piece.contains(char::is_whitespace) || piece.ends_with('/') {
            continue;
        }
        let mut parts = folder.clone();
        for segment in piece.split('/') {
            match segment {
                "." => {}
                ".." => {
                    parts.pop();
                }
                s => parts.push(s),
            }
        }
        found.push(parts.join("/"));
    }
    found
}

/// The browser files a page needs, with everything they import.
fn closure(roots: impl IntoIterator<Item = String>, into: &mut BTreeSet<String>) {
    let mut queue: Vec<String> = roots.into_iter().collect();
    while let Some(path) = queue.pop() {
        if !into.insert(path.clone()) {
            continue;
        }
        if let Some(bytes) = client(&path) {
            if path.ends_with(".js") {
                queue.extend(imports(&path, &String::from_utf8_lossy(bytes)));
            }
        }
    }
}

/// The document of one page: its head, with wacss's stylesheet and the browser code it needs, then
/// the body the server bundle drew.
fn document(lang: &str, page: &Value, drawn: &Drawn) -> String {
    let mut head = vec![
        r#"<meta charset="utf-8">"#.to_string(),
        r#"<meta name="viewport" content="width=device-width, initial-scale=1">"#.to_string(),
        format!("<title>{}</title>", escape(page["title"].as_str().unwrap_or_default())),
    ];
    if let Some(description) = page["description"].as_str() {
        head.push(format!(r#"<meta name="description" content="{}">"#, escape(description)));
    }
    head.push(r#"<link rel="stylesheet" href="/wacss/wacss.css">"#.into());
    for name in &drawn.islands {
        let css = format!("components/{name}/{name}.css");
        if client(&css).is_some() {
            head.push(format!(r#"<link rel="stylesheet" href="/wacss/{css}">"#));
        }
    }
    head.push(drawn.head.clone());
    for name in &drawn.enhance {
        head.push(format!(r#"<script type="module" src="/wacss/components/{name}/{name}.client.js"></script>"#));
    }
    if !drawn.islands.is_empty() {
        head.push(r#"<script type="module" src="/wacss/lib/islands.js"></script>"#.into());
    }
    format!(
        "<!doctype html>\n<html lang=\"{}\">\n<head>\n{}\n</head>\n{}\n</html>\n",
        escape(lang),
        head.into_iter().filter(|h| !h.is_empty()).collect::<Vec<_>>().join("\n"),
        drawn.body
    )
}

/// Visit every file in an embedded folder and the folders inside it.
fn every_file(dir: &'static include_dir::Dir<'static>, visit: &mut impl FnMut(&'static include_dir::File<'static>)) {
    for file in dir.files() {
        visit(file);
    }
    for inner in dir.dirs() {
        every_file(inner, visit);
    }
}

/// A page that leads on to another address at once.
fn redirect(to: &str) -> String {
    let to = escape(to);
    format!(
        "<!doctype html>\n<html>\n<head>\n<meta charset=\"utf-8\">\n<meta http-equiv=\"refresh\" content=\"0; url={to}\">\n<link rel=\"canonical\" href=\"{to}\">\n<title>{to}</title>\n</head>\n</html>\n"
    )
}

/// Every file of a site that has already been checked.
pub fn build(site: &Value, renderer: &Renderer) -> Result<Files, Vec<String>> {
    let lang = site["lang"].as_str().unwrap_or_default();
    let mut files = Files::new();
    let mut errors = Vec::new();
    let mut browser = BTreeSet::new();
    for (path, page) in site["pages"].as_object().into_iter().flatten() {
        match renderer.page(&page["items"]) {
            Ok(drawn) => {
                for message in &drawn.messages {
                    eprintln!("wacss: warning: site.pages[\"{path}\"]: {message}");
                }
                let mut roots = Vec::new();
                if !drawn.islands.is_empty() {
                    roots.push("lib/islands.js".to_string());
                }
                roots.extend(drawn.islands.iter().map(|n| format!("components/{n}/{n}.js")));
                roots.extend(drawn.islands.iter().map(|n| format!("components/{n}/{n}.css")));
                roots.extend(drawn.enhance.iter().map(|n| format!("components/{n}/{n}.client.js")));
                closure(roots, &mut browser);
                files.insert(file_for(path), document(lang, page, &drawn).into_bytes());
            }
            Err(e) => errors.push(format!("site.pages[\"{path}\"]: {e}")),
        }
    }
    if !errors.is_empty() {
        return Err(errors);
    }
    for (from, to) in site["redirects"].as_object().into_iter().flatten() {
        files.insert(file_for(from), redirect(to.as_str().unwrap_or("/")).into_bytes());
    }
    files.insert("wacss/wacss.css".into(), assets::STYLESHEET.as_bytes().to_vec());
    files.insert("wacss/tokens.json".into(), assets::TOKENS.as_bytes().to_vec());
    every_file(&assets::FONTS, &mut |file| {
        files.insert(format!("wacss/fonts/{}", file.path().display()), file.contents().to_vec());
    });
    for path in browser {
        if let Some(bytes) = client(&path) {
            files.insert(format!("wacss/{path}"), bytes.to_vec());
        }
    }
    Ok(files)
}
