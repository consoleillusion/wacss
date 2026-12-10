// Serves a site while it is being written: built into memory, served at an address on this
// computer, and built again whenever the site file changes. A site that fails its check is served
// as a page listing its problems, so the browser shows them where the site was.
use std::path::Path;
use std::time::{Duration, SystemTime};
use tiny_http::{Header, Response, Server};

use crate::site::Files;

/// The type of a file, by its extension.
fn content_type(path: &str) -> &'static str {
    match path.rsplit('.').next().unwrap_or_default() {
        "html" => "text/html; charset=utf-8",
        "css" => "text/css; charset=utf-8",
        "js" => "text/javascript; charset=utf-8",
        "json" => "application/json",
        "woff2" => "font/woff2",
        "svg" => "image/svg+xml",
        "webp" => "image/webp",
        _ => "application/octet-stream",
    }
}

/// The page shown in place of a site that could not be built.
fn problems(errors: &[String]) -> Files {
    let list: String = errors
        .iter()
        .map(|e| format!("<li>{}</li>", e.replace('&', "&amp;").replace('<', "&lt;")))
        .collect();
    let html = format!(
        "<!doctype html>\n<html lang=\"en\">\n<head>\n<meta charset=\"utf-8\">\n<title>wacss: the site has problems</title>\n</head>\n<body>\n<h1>The site has problems</h1>\n<ul>{list}</ul>\n</body>\n</html>\n"
    );
    Files::from([("index.html".to_string(), html.into_bytes())])
}

/// When a file last changed, if it can be read.
fn modified(path: &Path) -> Option<SystemTime> {
    std::fs::metadata(path).and_then(|m| m.modified()).ok()
}

/// Serve the site at this port until the program is stopped, building it again when it changes.
pub fn serve(site_file: &Path, port: u16, build: impl Fn(&Path) -> Result<Files, Vec<String>>) -> Result<(), String> {
    let address = format!("127.0.0.1:{port}");
    let server = Server::http(&address).map_err(|e| format!("cannot serve at {address}: {e}"))?;
    let rebuild = |when: &str| match build(site_file) {
        Ok(files) => {
            eprintln!("wacss: {when} {} files; serving at http://{address}/", files.len());
            files
        }
        Err(errors) => {
            for e in &errors {
                eprintln!("wacss: {e}");
            }
            problems(&errors)
        }
    };
    let mut files = rebuild("built");
    let mut seen = modified(site_file);
    loop {
        if let Ok(Some(request)) = server.recv_timeout(Duration::from_millis(400)) {
            let url = request.url().split(['?', '#']).next().unwrap_or("/").trim_start_matches('/').to_string();
            let found = [url.clone(), format!("{}/index.html", url.trim_end_matches('/')), "index.html".into()]
                .into_iter()
                .filter(|p| url.is_empty() || p != "index.html")
                .find(|p| files.contains_key(p.trim_start_matches('/')));
            let response = match found {
                Some(p) => {
                    let p = p.trim_start_matches('/').to_string();
                    let header = Header::from_bytes("Content-Type", content_type(&p)).expect("a valid header");
                    Response::from_data(files[&p].clone()).with_header(header)
                }
                None => Response::from_string("Not found").with_status_code(404),
            };
            let _ = request.respond(response);
        }
        let now = modified(site_file);
        if now != seen {
            seen = now;
            files = rebuild("rebuilt");
        }
    }
}
