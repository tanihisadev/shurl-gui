# What is Shurl GUI?

Shurl GUI is a desktop interface for [Shurl](https://github.com/tanihisadev/shurl), a URL shortener built in Rust. It provides the same functionality as the CLI tool in a native desktop window, without needing to touch a terminal.

Built as part of a learning project to explore Rust, Tauri, and desktop application development.

## Requirements

- [Rust](https://rustup.rs) (installed via `rustup`, minimum version 1.77.2)
- [Node.js](https://nodejs.org) (minimum version 18.0.0)
- [Tauri CLI](https://tauri.app) (installed automatically by the install script if missing)

The following system libraries are also required. The install script will check for these and tell you exactly what to install if anything is missing:

| Library          | Arch/Manjaro/CachyOS              | Debian/Ubuntu                    | Fedora                        |
|------------------|-----------------------------------|----------------------------------|-------------------------------|
| `webkit2gtk-4.1` | `webkit2gtk-4.1`                  | `libwebkit2gtk-4.1-dev`          | `webkit2gtk4.1-devel`         |
| `gtk+-3.0`       | `gtk3`                            | `libgtk-3-dev`                   | `gtk3-devel`                  |
| `librsvg-2.0`    | `librsvg`                         | `librsvg2-dev`                   | `librsvg2-devel`              |

## Installation

Clone the repository and run the install script:

```bash
git clone https://github.com/tanihisadev/shurl-gui.git
cd shurl-gui
chmod +x install.sh
./install.sh
```

The install script will:

- Verify Rust, Node.js and Tauri CLI meet minimum version requirements
- Check all required system libraries are present and tell you how to install any that are missing
- Check all required project files are present
- Build a release binary
- Install the binary to `~/.local/bin/`
- Install the application icon
- Create a desktop entry so Shurl appears in your application menu

If the script reports missing system libraries, install them using the appropriate command for your distro from the table above, then re-run the script.

## Usage

Launch Shurl from your application menu, or run directly from the terminal:

```bash
shurl-gui
```

## Features

### URL Shortening

Paste any valid `http` or `https` URL into the input box and click **Shorten** (or press Enter). The shortened URL will appear in the result area.

### Providers

Choose between two shortening services:

| Provider  | Service                          |
|-----------|----------------------------------|
| `is.gd`   | Default, no account required     |
| `TinyURL` | Alternative, no account required |

### Strip Tracking (`Strip tracking`)

Strips known tracking parameters from the URL before shortening. Useful for removing identifiers added by platforms like Instagram and YouTube that track who shared a link.

Recognised parameters include:

| Parameter                                                             | Source          |
|-----------------------------------------------------------------------|-----------------|
| `igsh`, `igshid`                                                      | Instagram       |
| `si`, `is`                                                            | YouTube         |
| `utm_source`, `utm_medium`, `utm_campaign`, `utm_term`, `utm_content` | Universal UTM   |
| `fbclid`                                                              | Meta / Facebook |
| `gclid`, `gclsrc`                                                     | Google          |
| `ref_src`, `ref_url`                                                  | Twitter         |
| `ref`                                                                 | Generic         |

### Embed Friendly (`Embed friendly`)

Replaces the domain with an embed-friendly alternative before returning the URL. Useful for platforms like Discord where certain links do not generate previews.

| Original        | Replacement       |
|-----------------|-------------------|
| `instagram.com` | `kkinstagram.com` |
| `x.com`         | `fxtwitter.com`   |
| `twitter.com`   | `fxtwitter.com`   |
| `reddit.com`    | `rxddit.com`      |

Note: shortening is skipped when embed friendly is enabled, as shortened URLs prevent platforms from generating a preview.

### Auto Copy (`Auto copy`)

Enabled by default. Automatically copies the result to your clipboard when a URL is shortened or an embed URL is generated. Uncheck to disable.

A manual **Copy** button is also available in the result area regardless of this setting.

## Wayland

If you are running a Wayland compositor and the application fails to launch, the desktop entry created by the install script already includes the required fix. If launching manually from the terminal, prefix the command with:

```bash
WEBKIT_DISABLE_COMPOSITING_MODE=1 shurl-gui
```

## Project Structure

```
shurl-gui/
├── install.sh          # Installation script
├── ui/
│   └── index.html      # Frontend (HTML/CSS/JS)
└── src-tauri/
    ├── tauri.conf.json  # Tauri configuration
    ├── Cargo.toml       # Rust dependencies
    └── src/
        ├── main.rs      # Entry point
        └── lib.rs       # Tauri commands, wires frontend to shurl library
```

## Dependencies

| Crate              | Purpose                             |
|--------------------|-------------------------------------|
| `tauri`            | Desktop application framework       |
| `shurl`            | Core URL shortening logic (library) |
| `serde`            | Serialization / deserialization     |
| `tauri-plugin-log` | Logging support                     |

## Related

- [shurl](https://github.com/tanihisadev/shurl) — the CLI tool this GUI is built on top of

## License

MIT