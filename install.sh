#!/bin/bash
set -e

# Colours for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No colour

info()    { echo -e "${GREEN}[INFO]${NC} $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
error()   { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

# ─── Version checks ───────────────────────────────────────────────

MIN_RUST="1.77.2"
MIN_NODE="18.0.0"

check_version() {
    local name=$1
    local current=$2
    local required=$3

    if [ "$(printf '%s\n' "$required" "$current" | sort -V | head -n1)" = "$required" ]; then
        info "$name version $current is sufficient (required: $required)"
    else
        error "$name version $current is too old. Required: $required or newer."
    fi
}

info "Checking dependencies..."

# Rust
if ! command -v rustc &> /dev/null; then
    error "Rust is not installed. Please install it from https://rustup.rs"
fi
RUST_VERSION=$(rustc --version | awk '{print $2}')
check_version "Rust" "$RUST_VERSION" "$MIN_RUST"

# Cargo
if ! command -v cargo &> /dev/null; then
    error "Cargo is not installed. Please install Rust from https://rustup.rs"
fi

# Tauri CLI
if ! command -v cargo-tauri &> /dev/null && ! cargo tauri --version &> /dev/null 2>&1; then
    warn "Tauri CLI not found. Installing..."
    cargo install tauri-cli
fi
TAURI_VERSION=$(cargo tauri --version | awk '{print $2}')
info "Tauri CLI version: $TAURI_VERSION"

# Node
if ! command -v node &> /dev/null; then
    error "Node.js is not installed. Please install it from https://nodejs.org"
fi
NODE_VERSION=$(node --version | sed 's/v//')
check_version "Node.js" "$NODE_VERSION" "$MIN_NODE"

# WebKitGTK
if ! pkg-config --exists webkit2gtk-4.1 2>/dev/null; then
    warn "webkit2gtk-4.1 not detected. If the app fails to launch, install it with:"
    warn "  sudo pacman -S webkit2gtk-4.1   (Arch)"
    warn "  sudo apt install libwebkit2gtk-4.1-dev   (Debian/Ubuntu)"
fi

# ─── System dependency checks ─────────────────────────────────────

info "Checking system dependencies..."

check_system_dep() {
    local lib=$1
    local arch_pkg=$2
    local debian_pkg=$3
    local fedora_pkg=$4

    if pkg-config --exists "$lib" 2>/dev/null; then
        info "$lib found."
    else
        echo ""
        error "Missing system dependency: $lib
        
  Arch/Manjaro/CachyOS:
    sudo pacman -S $arch_pkg

  Debian/Ubuntu:
    sudo apt-get install $debian_pkg

  Fedora:
    sudo dnf install $fedora_pkg
    
  Please install the appropriate package and re-run the install script."
    fi
}

check_system_dep "webkit2gtk-4.1" \
    "webkit2gtk-4.1" \
    "libwebkit2gtk-4.1-dev" \
    "webkit2gtk4.1-devel"

check_system_dep "gtk+-3.0" \
    "gtk3" \
    "libgtk-3-dev" \
    "gtk3-devel"

check_system_dep "librsvg-2.0" \
    "librsvg" \
    "librsvg2-dev" \
    "librsvg2-devel"


# ─── File checks ──────────────────────────────────────────────────

info "Checking required files..."

REQUIRED_FILES=(
    "src-tauri/Cargo.toml"
    "src-tauri/src/lib.rs"
    "src-tauri/src/main.rs"
    "src-tauri/tauri.conf.json"
    "src-tauri/icons/128x128.png"
    "ui/index.html"
)

for file in "${REQUIRED_FILES[@]}"; do
    if [ ! -f "$file" ]; then
        error "Required file missing: $file — is the repository complete?"
    else
        info "Found: $file"
    fi
done

# ─── Build ────────────────────────────────────────────────────────

info "Building shurl-gui..."
cargo build --release --manifest-path src-tauri/Cargo.toml

# ─── Install ──────────────────────────────────────────────────────

BINARY_SRC="src-tauri/target/release/shurl-gui"
BINARY_DEST="$HOME/.local/bin/shurl-gui"
DESKTOP_PATH="$HOME/.local/share/applications/shurl-gui.desktop"
ICON_PATH="$HOME/.local/share/icons/shurl-gui.png"

if [ ! -f "$BINARY_SRC" ]; then
    error "Build succeeded but binary not found at $BINARY_SRC"
fi

info "Installing binary..."
mkdir -p "$HOME/.local/bin"
cp "$BINARY_SRC" "$BINARY_DEST"
chmod +x "$BINARY_DEST"

info "Installing icon..."
mkdir -p "$HOME/.local/share/icons"
cp src-tauri/icons/128x128.png "$ICON_PATH"

info "Creating desktop entry..."
mkdir -p "$HOME/.local/share/applications"
cat > "$DESKTOP_PATH" << EOF
[Desktop Entry]
Name=Shurl
Comment=URL Shortener
Exec=env WEBKIT_DISABLE_COMPOSITING_MODE=1 $BINARY_DEST
Icon=$ICON_PATH
Terminal=false
Type=Application
Categories=Utility;
EOF

info "Updating desktop database..."
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

# ─── Done ─────────────────────────────────────────────────────────

echo ""
info "Shurl has been installed successfully!"
info "Binary: $BINARY_DEST"
info "Desktop entry: $DESKTOP_PATH"
echo ""
warn "Note: If you are on Wayland and the app fails to launch, the desktop"
warn "entry already includes the required WEBKIT_DISABLE_COMPOSITING_MODE=1 fix."