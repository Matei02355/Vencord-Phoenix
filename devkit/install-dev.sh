#!/usr/bin/env bash
# Install the Vencord-Phoenix DEVELOPMENT build (macOS/Linux).
# Copies the dev bundle into your Vencord data dist/ and patches classic
# Discord with VENCORD_DEV_INSTALL=1 so the Installer never overwrites
# your local dev files with the stable release.
#
# Usage:  ./install-dev.sh [path-to-Discord.app]
set -euo pipefail
cd "$(dirname "$0")"

case "$(uname -s)" in
  Darwin*) DATA_DIR="$HOME/Library/Application Support/Vencord" ;;
  *)       DATA_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/Vencord" ;;
esac
DIST_DIR="$DATA_DIR/dist"
INSTALLER="${INSTALLER:-}"

echo "==> Installing dev bundle -> $DIST_DIR"
mkdir -p "$DIST_DIR"
cp dist-desktop/patcher.js dist-desktop/preload.js dist-desktop/vencordDesktopMain.js \
   dist-desktop/vencordDesktopPreload.js dist-desktop/vencordDesktopRenderer.js \
   dist-desktop/vencordDesktopRenderer.css \
   dist-web/renderer.js dist-web/renderer.css "$DIST_DIR/"
echo '{"name":"vencord-dev"}' > "$DIST_DIR/package.json"

if [ -z "$INSTALLER" ]; then
  for cand in "../installer/VencordInstallerCli-$(uname -s | tr '[:upper:]' '[:lower:]')-arm64" \
              "../installer/VencordInstallerCli-darwin-arm64" \
              "../installer/VencordInstallerCli-linux-amd64" \
              "../installer/VencordInstallerCli-linux-arm64"; do
    [ -x "$cand" ] && INSTALLER="$cand" && break
  done
fi
[ -n "$INSTALLER" ] && [ -x "$INSTALLER" ] || {
  echo "!! Installer CLI not found. Pass INSTALLER=/path/to/VencordInstallerCli-... and re-run."; exit 1; }

echo "==> Patching Discord (dev install) with $INSTALLER"
if [ $# -ge 1 ]; then
  VENCORD_DEV_INSTALL=1 "$INSTALLER" --install --location "$1"
else
  VENCORD_DEV_INSTALL=1 "$INSTALLER" --install
fi
echo "==> Done. Restart Discord: Settings -> Vencord shows '(Dev)', HelloPhoenixDev is in the plugin list."
