// Draws pages with the server bundle, run in QuickJS. The bundle is loaded once; each page is one
// call to its renderPage, which takes the page's items as JSON and returns the page's head and body
// and the browser code it needs.
use rquickjs::{CatchResultExt, Context, Function, Module, Runtime};
use serde_json::Value;

use crate::assets;

/// A page as the server bundle drew it.
pub struct Drawn {
    pub head: String,
    pub body: String,
    pub islands: Vec<String>,
    pub enhance: Vec<String>,
    /// What the components wrote to the console while the page was drawn.
    pub messages: Vec<String>,
}

pub struct Renderer {
    _runtime: Runtime,
    context: Context,
}

/// The names in a JSON list of strings.
fn names(value: &Value) -> Vec<String> {
    value.as_array().into_iter().flatten().filter_map(|v| v.as_str().map(String::from)).collect()
}

impl Renderer {
    /// Start QuickJS and load the server bundle into it.
    pub fn new() -> Result<Renderer, String> {
        let runtime = Runtime::new().map_err(|e| e.to_string())?;
        runtime.set_max_stack_size(16 * 1024 * 1024);
        let context = Context::full(&runtime).map_err(|e| e.to_string())?;
        context.with(|ctx| {
            Module::evaluate(ctx.clone(), "server", assets::SERVER)
                .and_then(|promise| promise.finish::<()>())
                .catch(&ctx)
                .map_err(|e| format!("the server bundle did not load: {e}"))
        })?;
        Ok(Renderer { _runtime: runtime, context })
    }

    /// Draw one page from its items.
    pub fn page(&self, items: &Value) -> Result<Drawn, String> {
        let out: String = self.context.with(|ctx| {
            let render: Function = ctx.globals().get("renderPage").map_err(|e| e.to_string())?;
            render.call((items.to_string(),)).catch(&ctx).map_err(|e| e.to_string())
        })?;
        let drawn: Value = serde_json::from_str(&out).map_err(|e| e.to_string())?;
        Ok(Drawn {
            head: drawn["head"].as_str().unwrap_or_default().to_string(),
            body: drawn["body"].as_str().unwrap_or_default().to_string(),
            islands: names(&drawn["islands"]),
            enhance: names(&drawn["enhance"]),
            messages: names(&drawn["messages"]),
        })
    }
}
