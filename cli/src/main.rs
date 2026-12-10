// wacss: builds a website from a JSON file of wacss components.
//
//   wacss build <site.json> <folder>   check the site, then write it to the folder
//   wacss serve <site.json> [port]     serve it on this computer, building it again when it changes
//   wacss check <site.json>            check the site and report every problem
//
// The site file, its checks and the files written are described in the book's chapter on the
// site as data.
mod assets;
mod check;
mod render;
mod serve;
mod site;

use serde_json::Value;
use std::path::{Path, PathBuf};
use std::process::ExitCode;

const USAGE: &str = "usage:
  wacss build <site.json> <folder>   check the site, then write it to the folder
  wacss serve <site.json> [port]     serve it at http://127.0.0.1:<port>/ (4321 by default), building it again when it changes
  wacss check <site.json>            check the site and report every problem";

/// The file left in a folder the binary built, so that a later build may replace the folder.
const MARKER: &str = ".wacss";

/// Read and parse a site file.
fn read(path: &Path) -> Result<Value, Vec<String>> {
    let text = std::fs::read_to_string(path).map_err(|e| vec![format!("{}: {e}", path.display())])?;
    serde_json::from_str(&text).map_err(|e| vec![format!("{}: not valid JSON: {e}", path.display())])
}

/// Read, check and build a site, returning its files or every problem found.
fn build(path: &Path, schemas: &check::Schemas, renderer: &render::Renderer) -> Result<site::Files, Vec<String>> {
    let site = read(path)?;
    let errors = check::check(&site, schemas);
    if !errors.is_empty() {
        return Err(errors);
    }
    site::build(&site, renderer)
}

/// Write a site's files into a folder: a new or empty one, or one this binary built before, which
/// is emptied first.
fn write(files: &site::Files, folder: &Path) -> Result<(), String> {
    if folder.exists() {
        let empty = std::fs::read_dir(folder).map_err(|e| e.to_string())?.next().is_none();
        if !empty && !folder.join(MARKER).exists() {
            return Err(format!(
                "{} is not empty and was not built by wacss; choose an empty folder",
                folder.display()
            ));
        }
        std::fs::remove_dir_all(folder).map_err(|e| e.to_string())?;
    }
    for (path, bytes) in files {
        let to = folder.join(path);
        std::fs::create_dir_all(to.parent().expect("a file is in a folder")).map_err(|e| e.to_string())?;
        std::fs::write(&to, bytes).map_err(|e| format!("{}: {e}", to.display()))?;
    }
    std::fs::write(folder.join(MARKER), "Built by wacss. The next build empties this folder first.\n")
        .map_err(|e| e.to_string())
}

/// Report problems and fail.
fn fail(errors: &[String]) -> ExitCode {
    for e in errors {
        eprintln!("wacss: {e}");
    }
    ExitCode::FAILURE
}

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let args: Vec<&str> = args.iter().map(String::as_str).collect();
    let schemas = check::Schemas::load();
    match args.as_slice() {
        ["check", file] => {
            let errors = match read(Path::new(file)) {
                Ok(site) => check::check(&site, &schemas),
                Err(errors) => errors,
            };
            if !errors.is_empty() {
                return fail(&errors);
            }
            eprintln!("wacss: {file} is a valid site of {} components", schemas.titles().len());
            ExitCode::SUCCESS
        }
        ["build", file, folder] => {
            let renderer = match render::Renderer::new() {
                Ok(r) => r,
                Err(e) => return fail(&[e]),
            };
            let files = match build(Path::new(file), &schemas, &renderer) {
                Ok(files) => files,
                Err(errors) => return fail(&errors),
            };
            if let Err(e) = write(&files, &PathBuf::from(folder)) {
                return fail(&[e]);
            }
            eprintln!("wacss: wrote {} files to {folder}", files.len());
            ExitCode::SUCCESS
        }
        ["serve", file] | ["serve", file, _] => {
            let port = match args.get(2).map(|p| p.parse::<u16>()) {
                None => 4321,
                Some(Ok(port)) => port,
                Some(Err(_)) => return fail(&[format!("{} is not a port number", args[2])]),
            };
            let renderer = match render::Renderer::new() {
                Ok(r) => r,
                Err(e) => return fail(&[e]),
            };
            match serve::serve(Path::new(file), port, |path| build(path, &schemas, &renderer)) {
                Ok(()) => ExitCode::SUCCESS,
                Err(e) => fail(&[e]),
            }
        }
        _ => {
            eprintln!("{USAGE}");
            ExitCode::FAILURE
        }
    }
}
