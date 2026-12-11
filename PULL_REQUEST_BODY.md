## Summary

Adds Discord **Phoenix** (the new native Rust/GPUI desktop client) support to the Installer:

- **Detection everywhere** (macOS `.app`, Windows `%LOCALAPPDATA%`, Linux): Phoenix installs have no `app.asar`, so today they are silently skipped ("No Discord install found") or fail obscurely when a `--location` is forced. This detects them (launcher version `0.x.y`/`2.x.y` + no asar on macOS; bare `DiscordDevelopment.exe` with no `resources/app.asar` on Windows; bare executable on Linux) and surfaces them in the picker with a `[Phoenix/Rust]` badge.
- **Safe refusal:** patch / unpatch / OpenAsar now refuse Phoenix installs with a clear explanation (Phoenix has no Electron/JS surface for Vencord to patch) instead of a cryptic rename error. Classic installs sort first so `--branch auto` never silently selects Phoenix.
- **New `--phoenix` CLI flow:** downloads the latest official Phoenix build from Discord's manifest (`updates.discord.com/distributions/phoenix`), verifies SHA-256, then binary-patches it (access gate + Experiments) using Vendicated's DiscordPhoenixPatcher desktop sources **embedded** via `go:embed` and run with the user's Node ≥ 22 — no extra downloads, never touches the stock install. Flags: `--phoenix-output`, `--phoenix-no-experiments`, `--phoenix-launch`.
- Unit tests for version-string parsing, platform/arch mapping, and macOS/Windows detection fixtures.

Code changes are in `cli.go`, `gui.go`, `patcher.go`, `openasar.go`, `util.go`, `find_shared.go`, `find_discord_{darwin,windows,linux}.go`, `relaunch.go`, plus new `phoenix.go` / `phoenix_test.go` / `phoenixpatcher/`.

## Why

Discord is migrating desktop to Phoenix (already the installed build for many users). Today the Installer either finds nothing or errors confusingly on Phoenix installs. Detecting them and explaining the limitation — plus offering the `--phoenix` download-and-patch flow that's already proven in [Vendicated/DiscordPhoenixPatcher](https://github.com/Vendicated/DiscordPhoenixPatcher) — keeps those users from thinking the Installer is broken.

**Important:** Vencord plugins themselves cannot run inside Phoenix (no JS/Electron layer). This PR does not pretend otherwise — it detects, explains, and offers the patched-Phoenix download. Classic Electron installs are unaffected.

## Testing

- `go vet -tags cli ./...` — clean (also cross-vetted: windows/amd64, windows/arm64, linux/amd64, linux/arm64, darwin/amd64)
- `go test -tags cli -run Phoenix ./...` — 5/5 pass
- GUI (`go vet` default tags) — clean
- Live check: Installer detects the installed Phoenix `Discord.app` / `Discord Canary.app` and refuses `--install`/`--uninstall` on them with the explanation (exit 1, no files touched)

Happy to split this into PR1 (detection + guards) and PR2 (`--phoenix` flow) if you'd prefer a smaller review.

Binaries (patched Phoenix builds for all 6 platform/arch combos + cross-compiled Installers) are distributed via GitHub Release assets on the fork repo — not in this PR.
