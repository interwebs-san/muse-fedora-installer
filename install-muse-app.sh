#!/usr/bin/env bash
#
# Muse — Fedora desktop installer.
#
# There is no official Muse app for Linux. Meta ships Mac, iOS, Android
# and web only, and the Mac app is just the web app (https://muse.ai) in
# its own window. This installer builds the same thing for Fedora: a
# desktop entry that opens Muse in a standalone Chrome/Chromium app window.
#
# What it does:
#   1. Finds Chrome or Chromium on the laptop.
#   2. Tries to download Muse's icon from muse.ai; falls back to a stock
#      icon if the download is blocked.
#   3. Writes ~/.local/share/applications/muse.desktop (Muse in the app menu).
#
# What it does NOT do:
#   - It does not install a native app (none exists for Linux).
#   - It does not touch your Muse account or sign you in — you sign in
#     once in the window, and the browser remembers it like any site.
#   - It is not Muse Code (the CLI coding agent) — that is a separate
#     Meta product with its own installer.
#
# Usage (on your Fedora laptop):
#   ./install-muse-app.sh
#   ./install-muse-app.sh --check-only   # show the plan, change nothing
#   ./install-muse-app.sh --uninstall    # remove the desktop entry + icon
#
set -euo pipefail

APP_NAME="Muse"
APP_URL="https://muse.ai"
DESKTOP_FILE="$HOME/.local/share/applications/muse.desktop"
ICON_DIR="$HOME/.local/share/icons"
ICON_FILE="$ICON_DIR/muse.ico"
FALLBACK_ICON="applications-internet"
CHECK_ONLY=0
UNINSTALL=0

usage() {
    sed -n '2,27p' "$0" | sed 's/^# \?//'
    echo ""
    echo "Options:"
    echo "  --check-only     show what would be done, change nothing"
    echo "  --uninstall      remove the desktop entry and downloaded icon"
    echo "  --help           show this text"
}

die()  { echo "error: $*" >&2; exit 1; }
info() { echo "==> $*"; }
warn() { echo "warning: $*" >&2; }

while [ $# -gt 0 ]; do
    case "$1" in
        --check-only) CHECK_ONLY=1; shift ;;
        --uninstall)  UNINSTALL=1; shift ;;
        --help|-h)    usage; exit 0 ;;
        --*)          die "unknown option: $1 (see --help)" ;;
        *)            die "this installer takes no file argument (see --help)" ;;
    esac
done

if [ "$UNINSTALL" -eq 1 ]; then
    rm -f "$DESKTOP_FILE" "$ICON_FILE"
    echo "Removed $DESKTOP_FILE and $ICON_FILE (if they existed)."
    echo "Muse itself is a web app — nothing else was installed, so there is nothing else to remove."
    exit 0
fi

# --- find a browser ---------------------------------------------------------
BROWSER=""
for candidate in google-chrome-stable google-chrome chromium chromium-browser; do
    if command -v "$candidate" >/dev/null 2>&1; then BROWSER="$candidate"; break; fi
done
if [ -z "$BROWSER" ]; then
    die "no Chrome or Chromium found. Install Google Chrome (https://www.google.com/chrome/) or run: sudo dnf install chromium — then re-run this script."
fi
info "browser found: $BROWSER"

if [ "$CHECK_ONLY" -eq 1 ]; then
    echo ""
    echo "Check passed. This script would:"
    echo "  1. Try to download Muse's icon to $ICON_FILE (stock icon if blocked)"
    echo "  2. Write a desktop entry at $DESKTOP_FILE"
    echo "     (launches: $BROWSER --app=$APP_URL)"
    echo "Nothing was changed."
    exit 0
fi

# --- icon -------------------------------------------------------------------
ICON_VALUE="$FALLBACK_ICON"
if command -v curl >/dev/null 2>&1; then
    mkdir -p "$ICON_DIR"
    info "trying to download Muse's icon..."
    if curl -fsSL --max-time 20 \
            -A "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36" \
            "$APP_URL/favicon.ico" -o "$ICON_FILE" 2>/dev/null \
       && [ -s "$ICON_FILE" ] \
       && file -b "$ICON_FILE" 2>/dev/null | grep -qiE 'image|icon'; then
        info "icon downloaded: $ICON_FILE"
        ICON_VALUE="$ICON_FILE"
    else
        warn "could not download a usable icon from muse.ai (it blocks plain downloads) — using the stock $FALLBACK_ICON icon instead."
        rm -f "$ICON_FILE"
    fi
else
    warn "curl is not installed, so the icon cannot be downloaded — using the stock $FALLBACK_ICON icon instead."
fi

# --- desktop entry ------------------------------------------------------------
info "writing desktop entry $DESKTOP_FILE ..."
mkdir -p "$(dirname "$DESKTOP_FILE")"
cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Name=Muse
Comment=Your personal AI agent — Muse on the web, in its own window
Exec=$BROWSER --app=$APP_URL --class=Muse
Type=Application
Categories=Network;Chat;
Keywords=AI;assistant;chat;Muse;
Icon=$ICON_VALUE
Terminal=false
StartupNotify=true
StartupWMClass=Muse
EOF
if command -v desktop-file-validate >/dev/null 2>&1; then
    desktop-file-validate "$DESKTOP_FILE" || warn "desktop-file-validate reported a problem with the entry (it may still work)."
fi

echo ""
echo "Done, zack-kun. Muse is in your app menu now:"
echo "  entry:   $DESKTOP_FILE"
echo "  icon:    $ICON_VALUE"
echo "  browser: $BROWSER"
echo ""
echo "Open it from the app menu and sign in once — the browser remembers"
echo "you after that, like any site. For Muse in Chrome's side panel instead,"
echo "there is also the extension: https://muse.ai/chrome-extension"
echo ""
echo "To remove it later: ./install-muse-app.sh --uninstall"
