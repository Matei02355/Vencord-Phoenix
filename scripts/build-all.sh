#!/usr/bin/env bash
# Full Vencord-Phoenix release build.
#
#   ./scripts/build-all.sh              Vencord bundles + Installer binaries
#   ./scripts/build-all.sh --phoenix    + all 6 patched Phoenix zips (~2 GB downloads)
#
# Requires: Node >= 22, pnpm 12, Go >= 1.25 (or $GO_BIN), git, curl.
# Output:   release/ (phoenix/, installer/, vencord/, SHA256SUMS.txt)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
GO="${GO_BIN:-$(command -v go || echo /tmp/goroot/bin/go)}"
export GOCACHE="${GOCACHE:-$ROOT/.gocache}" GOPATH="${GOPATH:-$ROOT/.gopath}" GOTOOLCHAIN=local

echo "==> Vencord (desktop + web bundles)"
(cd Vencord && pnpm install --frozen-lockfile && pnpm buildStandalone && pnpm buildWebStandalone)

mkdir -p release/vencord/dist-desktop release/vencord/dist-web release/installer release/phoenix
cp Vencord/dist/patcher.js Vencord/dist/preload.js Vencord/dist/vencordDesktopMain.js \
   Vencord/dist/vencordDesktopPreload.js Vencord/dist/vencordDesktopRenderer.js \
   Vencord/dist/vencordDesktopRenderer.css release/vencord/dist-desktop/
cp Vencord/dist/renderer.js Vencord/dist/renderer.css Vencord/dist/Vencord.user.js \
   Vencord/dist/extension.js Vencord/dist/browser.js release/vencord/dist-web/
cp Vencord/dist/extension-chrome.zip Vencord/dist/extension-firefox.zip release/vencord/

echo "==> Phoenix Installer (cross-compiled CLI, all targets) + tests"
(cd Installer && "$GO" vet -tags cli ./... && "$GO" test -tags cli -run Phoenix ./...)
HASH="$(git -C Installer rev-parse --short HEAD)"
LDFLAGS="-s -w -X vencordinstaller/buildinfo.InstallerGitHash=$HASH -X vencordinstaller/buildinfo.InstallerTag=v1.0.0-phoenix"
build_cli() { # GOOS GOARCH outfile
  (cd Installer && CGO_ENABLED=0 GOOS=$1 GOARCH=$2 "$GO" build -tags "static cli" -ldflags "$LDFLAGS" -o "$ROOT/release/installer/$3" .)
  echo "    built $3"
}
build_cli darwin arm64 VencordInstallerCli-darwin-arm64
build_cli darwin amd64 VencordInstallerCli-darwin-amd64
build_cli windows amd64 VencordInstallerCli-windows-amd64.exe
build_cli windows arm64 VencordInstallerCli-windows-arm64.exe
build_cli linux amd64 VencordInstallerCli-linux-amd64
build_cli linux arm64 VencordInstallerCli-linux-arm64
chmod +x release/installer/VencordInstallerCli-* 2>/dev/null || true

if [[ "${1:-}" == "--phoenix" ]]; then
  echo "==> Patched Phoenix builds (official DiscordPhoenixPatcher, all platforms)"
  for spec in "osx arm64" "osx x64" "win x64" "win arm64" "linux x64" "linux arm64"; do
    set -- $spec
    echo "    Phoenix $1/$2 ..."
    (cd DiscordPhoenixPatcher && node scripts/patchDesktop.ts --platform "$1" --architecture "$2" \
      --output "$ROOT/release/phoenix/discord-phoenix-$1-$2.zip" --force)
  done
fi

echo "==> Checksums"
(cd release && find phoenix installer vencord -type f ! -name SHA256SUMS.txt -print0 \
  | sort -z | xargs -0 shasum -a 256 > SHA256SUMS.txt)
echo "Done. Artifacts in release/ — see release/README-INSTALL.md"
