// The files the binary carries: wacss's stylesheet, fonts and tokens, the server bundle that draws
// pages, and the browser code. All are built into dist/ by `bun run build:site` before the binary
// is compiled.
use include_dir::{include_dir, Dir};

/// Every component compiled for the server, in one ES module that QuickJS runs.
pub const SERVER: &str = include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/../dist/site/server.js"));

/// Every token with its references, the vocabulary and each component's schema.
pub const TOKENS: &str = include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/../dist/tokens.json"));

/// The complete stylesheet.
pub const STYLESHEET: &str = include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/../dist/wacss.css"));

/// The bundled fonts, which the stylesheet points to.
pub static FONTS: Dir = include_dir!("$CARGO_MANIFEST_DIR/../dist/fonts");

/// The browser code: the loader, each component's module and script, and their shared chunks.
pub static CLIENT: Dir = include_dir!("$CARGO_MANIFEST_DIR/../dist/site/client");
