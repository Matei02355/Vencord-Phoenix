# Vencord for Discord Phoenix (Rust build)

A Vencord build that works **with** Discord's new native Rust desktop client
("Phoenix", GPUI-based) instead of breaking on it — plus the classic Vencord
Electron build, the web/userscript build, and cross-platform Installer
binaries for Windows, macOS and Linux.

> **The honest one-liner:** Phoenix is a compiled Rust binary. It has no
> Electron, no `app.asar`, and no JavaScript for Vencord to patch, so
> Chromium-style Vencord plugins cannot literally run inside it. What this
> release does instead:
>
> 1. **Detects Phoenix everywhere** (macOS `.app`, Windows `%LOCALAPPDATA%`,
>    Linux) and refuses to "patch" it with a clear explanation — upstream
>    Vencord Installer either silently skips Phoenix or fails with a
>    confusing rename error.
> 2. **Ships patched Phoenix builds** for all 6 platform/arch combos
>    (access gate + Experiments unlocked, SHA-256 verified against Discord's
>    own manifest) — see `release/phoenix/`.
> 3. **Adds `--phoenix` to the Installer**: one command downloads the latest
>    official Phoenix build from Discord's CDN, verifies it, binary-patches
>    it with Vendicated's official patcher (embedded — no extra download),
>    and optionally launches it. Needs Node.js ≥ 22 on PATH.
> 4. **Ships the real Vencord** (built from source): desktop Electron bundles
>    for classic Discord, plus browser extension + userscript builds that
>    bring every Vencord plugin to Discord Web on any OS.
>
> If you want JS plugins on the *native* client, the ecosystem projects to
> watch are [Sunbird](https://github.com/sunbird-tools/sunbird),
> [Ashcord](https://github.com/Tjabooo/ashcord) (proxy-based),
> [RustCord](https://github.com/azfasty/rustcord) and
> [Workshop](https://github.com/workshop-client/workshop-client) (WASM).
> This repo deliberately does not fake that layer.

Client mods violate Discord's ToS. Use at your own risk.

## What's in `release/`

```text
release/
├── README-INSTALL.md          ← start here on the target machine
├── SHA256SUMS.txt             ← checksums for everything below
├── phoenix/
│   ├── discord-phoenix-osx-arm64.zip
│   ├── discord-phoenix-osx-x64.zip
│   ├── discord-phoenix-win-x64.zip
│   ├── discord-phoenix-win-arm64.zip
│   ├── discord-phoenix-linux-x64.zip
│   └── discord-phoenix-linux-arm64.zip
├── installer/
│   ├── VencordInstallerCli-windows-amd64.exe
│   ├── VencordInstallerCli-windows-arm64.exe
│   ├── VencordInstallerCli-darwin-arm64
│   ├── VencordInstallerCli-darwin-amd64
│   ├── VencordInstallerCli-linux-amd64
│   ├── VencordInstallerCli-linux-arm64
│   ├── VencordInstaller-darwin-arm64.zip      (GUI .app)
│   └── VencordInstallerGui-darwin-universal   (GUI binary)
└── vencord/
    ├── dist-desktop/          (patcher.js, preload.js, renderer — for the Installer / classic Discord)
    ├── dist-web/              (renderer.js, Vencord.user.js — userscript)
    ├── extension-chrome.zip
    └── extension-firefox.zip
```

Phoenix version: **2.0.101081** (linux/arm64: 2.0.2; win/arm64: 2.0.101056 —
see note below). Whatever Discord's `development` channel served at build
time; the patcher always verifies the SHA-256 from the manifest before
touching anything.

> **win/arm64 note:** the current upstream patchers (Vendicated's patcher
> and osfv/phoenix-patcher) both fail on win/arm64 — the experiment
> evaluator is a 4-instruction leaf thunk with zero padding and no unwind
> record, which the PE fallback (x64 `0xCC`-padding heuristic) misses.
> The shipped win/arm64 zip was therefore patched by hand with the same
> `return Some(true)` stub (`mov w0,#1; ret`) at the two evaluator thunks,
> verified byte-for-byte inside the zip. Upstream fix welcome.

## Quick start

### Windows / macOS / Linux — patched Phoenix (native Rust client)

1. Download the zip for your OS/arch from `phoenix/`.
2. Unzip it anywhere. Keep the files together.
3. Run the executable inside:
   - macOS: `Discord Development.app` (right-click → Open the first time —
     the patch invalidates Discord's signature)
   - Windows: `DiscordDevelopment.exe`
   - Linux: `bin/DiscordDevelopment`
4. Sign in. Experiments are already enabled in Settings.

Or with the Installer (needs Node.js ≥ 22):

```sh
VencordInstallerCli-windows-amd64.exe --phoenix
./VencordInstallerCli-darwin-arm64 --phoenix --phoenix-launch
```

### Classic Vencord (Electron Discord) — all plugins

Use the Installer CLI/GUI as usual:

```sh
./VencordInstallerCli-darwin-arm64 --install
VencordInstallerCli-windows-amd64.exe --install
```

If the selected install is Phoenix, this fork now says so explicitly and
points you at `--phoenix` instead of failing obscurely. Classic installs
are always preferred over Phoenix ones in pickers/auto (`--branch auto`).

### Any OS, no install — Vencord in the browser

- Chrome/Edge/Brave: unzip `vencord/extension-chrome.zip`, load unpacked.
- Firefox: unzip `vencord/extension-firefox.zip`, "Load Temporary Add-on".
- Any browser + userscript manager (Violentmonkey etc.): install
  `vencord/dist-web/Vencord.user.js`, then open discord.com/app.

## How it works

| Layer | Mechanism |
|---|---|
| Classic Vencord | `app.asar` preload patch (unchanged upstream). Phoenix installs are detected and excluded from patching. |
| Phoenix unlock | Vendicated's [DiscordPhoenixPatcher](https://github.com/Vendicated/DiscordPhoenixPatcher): parses PE/Mach-O/ELF, finds the `2026-11-phoenix-app-access` / `2026-12-phoenix-app-access-desktop` experiment evaluators, rewrites them to return `Some(true)`. Pure JS, so it cross-builds every platform from any host. |
| Installer `--phoenix` | Embedded copy of the patcher sources (`go:embed phoenixpatcher/`), extracted to a temp dir and run with the user's Node type-stripping. Zero npm deps. |
| Phoenix detection | macOS: `Resources/launcher.conf`/`version` is `0.x.y`/`2.x.y` **and** no `app.asar`. Windows: bare `DiscordDevelopment.exe` with no `resources/app.asar`. Linux: bare executable with no `resources/app.asar`. `app.asar` presence always wins (classic). |

## Repo layout

```text
vencord-phoenix/
├── Vencord/                 upstream Vendicated/Vencord @ d2ca11f (v1.15.22)
├── DiscordPhoenixPatcher/   upstream Vendicated/DiscordPhoenixPatcher @ 839a0ad
├── Installer/               fork of Vencord/Installer @ 944a186 + Phoenix support
│   ├── phoenix.go           detection, manifest fetch, --phoenix flow
│   ├── phoenix_test.go      detection/platform unit tests
│   └── phoenixpatcher/      embedded DiscordPhoenixPatcher desktop sources
├── scripts/build-all.sh     full reproducible rebuild (Vencord + Phoenix + Installer)
├── .github/workflows/build.yml
└── release/                 built artifacts + checksums (see above)
```

All three upstreams are GPL-3.0 (Vencord/Installer) / ISC
(DiscordPhoenixPatcher); licenses are preserved in each tree.

## Rebuild everything

```sh
./scripts/build-all.sh            # Vencord bundles + Installer binaries (fast)
./scripts/build-all.sh --phoenix  # + all 6 Phoenix zips (~2 GB of downloads)
```

Requires Node ≥ 22, pnpm 12, Go ≥ 1.25. See `scripts/build-all.sh` header.

## CI

Push this folder to GitHub — `.github/workflows/build.yml` builds Vencord,
cross-compiles the Installer for all 6 targets, and (on `workflow_dispatch`
or tags) produces + uploads the Phoenix zips as release assets.

## Verification done for this release

- ✅ `pnpm buildStandalone` + `pnpm buildWebStandalone` clean (esbuild, no warnings)
- ✅ `go vet` (cli + gui) and `go test -tags cli -run Phoenix` — 5/5 pass, all GOOS/GOARCH vet clean
- ✅ Installer detects the Phoenix `Discord.app` + `Discord Canary.app` on the
  build machine and refuses `--install`/`--uninstall` with an explanation (exit 1, no files touched)
- ✅ Phoenix zips: built by the official patcher, SHA-256 verified in-pipeline
  (win/arm64 hand-patched — see note above — bytes re-verified from the zip)
- ⚠️ Phoenix apps are patched/unsigned: macOS Gatekeeper needs right-click→Open
  (or `xattr -dr com.apple.quarantine`); Windows SmartScreen likewise.
- ⚠️ Not yet run on a live Windows/Linux desktop — binaries are cross-compiled
  and format-verified (`file`), GUI only built for macOS (needs native CGO per-OS in CI).

## Credits

- [Vendicated/Vencord](https://github.com/Vendicated/Vencord) — the mod itself
- [Vendicated/DiscordPhoenixPatcher](https://github.com/Vendicated/DiscordPhoenixPatcher) — Phoenix unlock
- [Vencord/Installer](https://github.com/Vencord/Installer) — installer forked here
- Ecosystem: [Sunbird](https://github.com/sunbird-tools/sunbird),
  [Ashcord](https://github.com/Tjabooo/ashcord),
  [phoenix-patcher (Rust)](https://github.com/osfv/phoenix-patcher)
