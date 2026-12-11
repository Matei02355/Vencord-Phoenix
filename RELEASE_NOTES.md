# Vencord-Phoenix v1.0.0

Vencord (v1.15.22, built from source) + Phoenix-aware Installer + patched
Discord Phoenix builds for Windows, macOS and Linux.

## Downloads

- **Patched Phoenix (native Rust client)** — `phoenix/discord-phoenix-*.zip`
  for `osx|win|linux` × `x64|arm64`. Access gate + Experiments unlocked.
  Unzip and run `DiscordDevelopment` / `Discord Development.app`.
- **Installer** — `installer/VencordInstallerCli-*` for all 6 targets.
  Detects Phoenix installs, explains why Vencord can't patch them, and can
  fetch+patch the latest Phoenix itself: `--phoenix` (needs Node ≥ 22).
- **Vencord bundles** — `vencord/` desktop + web (extension/userscript).

Verify with `SHA256SUMS.txt`. See `README-INSTALL.md` in this release.

## Phoenix reality check

Phoenix is a compiled Rust/GPUI binary — no Electron, no JS. Vencord plugins
cannot run inside it; this release unlocks it and routes plugin users to the
classic Electron build or the browser build. Native plugin runtimes to watch:
Sunbird, Ashcord, Workshop, RustCord.
