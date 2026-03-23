use shurl::providers::Shortener;
use shurl::validator;
use shurl::stripper;
use shurl::embedder;
use shurl::clipboard;

#[tauri::command]
fn shorten_url(
    url: String,
    clean: bool,
    embed: bool,
    provider: String,
    auto_copy: bool,
) -> Result<String, String> {

    // Validate
    let url = validator::validate_url(&url)
        .map_err(|e| e.to_string())?;

    // Strip tracking if requested
    let url = if clean {
        stripper::strip_tracking(&url)
            .map_err(|e| e.to_string())?
    } else {
        url
    };

    // Embed if requested
    if embed {
        let embedded = embedder::embed_url(&url)
            .map_err(|e| e.to_string())?;
        if auto_copy {
            let _ = clipboard::copy_to_clipboard(&embedded);
        }
        return Ok(embedded);
    }

    // Select provider and shorten
    let shortener: Box<dyn Shortener> = match provider.as_str() {
        "tinyurl" => Box::new(shurl::providers::tinyurl::TinyUrlShortener),
        _ => Box::new(shurl::providers::isgd::IsgdShortener),
    };

    let shortened = shortener.shorten(&url)
        .map_err(|e| e.to_string())?;

    if auto_copy {
        let _ = clipboard::copy_to_clipboard(&shortened);
    }

    Ok(shortened)
}

#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    tauri::Builder::default()
        .invoke_handler(tauri::generate_handler![shorten_url])
        .setup(|app| {
            if cfg!(debug_assertions) {
                app.handle().plugin(
                    tauri_plugin_log::Builder::default()
                        .level(log::LevelFilter::Info)
                        .build(),
                )?;
            }
            Ok(())
        })
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}