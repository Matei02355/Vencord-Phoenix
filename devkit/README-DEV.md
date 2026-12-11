# Vencord-Phoenix DEVELOPMENT build — custom plugins

This is the **dev edition**: unstable, console-noisy, built for tinkering.
It includes everything in the stable build **plus**:

- **Dev-only plugins** compiled in (`.dev` targets — e.g. DevCompanion)
- `IS_DEV` tooling: DevTools auto-open helpers, `loadLazyChunks`, " (Dev)" badge in Settings → Vencord
- **Custom plugin support**: drop a folder in `src/userplugins/<yourPlugin>/`
  and it lands in the plugin list on the next build — no upstream PR needed
- A working sample: **`HelloPhoenixDev`** (`src/userplugins/helloPhoenixDev/index.ts`)

> ⚠️ Dev builds skip the stable updater check and can break when Discord
> ships client changes. Keep the stable `v1.0.0` release for daily use;
> use this one to develop plugins. Classic Electron Discord only —
> Phoenix (Rust) still has no JS surface (see repo README).

## Option 1 — just run it (prebuilt dev bundle, no Node needed)

| OS | Command (run inside this `dev/` folder) |
|---|---|
| macOS / Linux | `./install-dev.sh` |
| Windows (PowerShell) | `.\install-dev.ps1` |

Close Discord first if asked, then restart it. Look for:
Settings → Vencord → **"(Dev)"** badge, and **HelloPhoenixDev** in
Settings → Vencord → Plugins. Open the console (`Ctrl+Shift+I`) to see
`[HelloPhoenixDev]` log lines.

Browser instead? Chrome: unzip `extension-chrome-dev.zip` → load unpacked.
Firefox: unzip `extension-firefox-dev.zip` → Load Temporary Add-on.
Userscript: `dist-web/Vencord.user.js`.

Uninstall dev / go back to stable: `./install-dev.sh` with the stable
installer (`--uninstall`, then `--install` without `VENCORD_DEV_INSTALL=1`),
or just re-run the stable installer normally.

## Option 2 — develop your own plugins (live rebuild)

Requires Node ≥ 22 + pnpm 12.

```sh
git clone https://github.com/Matei02355/Vencord-Phoenix.git
cd Vencord-Phoenix/Vencord
cp -r ../release/dev/src/userplugins/helloPhoenixDev src/userplugins/myPlugin
# edit src/userplugins/myPlugin/index.ts — name MUST be the first property:
#   export default definePlugin({ name: "MyPlugin", ... })

pnpm install --frozen-lockfile
pnpm watch            # desktop: rebuilds on every save (inline sourcemaps)
# …in a second terminal, first time only:
VENCORD_DEV_INSTALL=1 ../release/installer/VencordInstallerCli-darwin-arm64 --install
```

Then just edit + save — `pnpm watch` recompiles, restart Discord (or
reload) to pick changes up. Web: `pnpm watchWeb`.

One-off builds: `pnpm buildDevStandalone`, `pnpm buildWebDevStandalone`
(scripts added in `package.json`). Type-check: `pnpm test:ts`.

## Writing a custom plugin (30-second version)

Create `src/userplugins/<folder>/index.ts`:

```ts
import { Logger } from "@utils/Logger";
import definePlugin from "@utils/types";

const logger = new Logger("MyPlugin");

export default definePlugin({
    name: "MyPlugin",               // must be first + simple string
    description: "What it does",
    authors: [{ name: "you", id: 0n }],
    start() { logger.info("started!"); },
    stop() { logger.info("stopped."); }
});
```

Folder-name suffixes control targets: `myPlugin.dev` (dev builds only),
`.web`, `.browser`, `.desktop`, `.discordDesktop`, `.vesktop`.
Full API: `src/api/`, `src/utils/types.ts` (`definePlugin`), and any
existing plugin under `src/plugins/` as a template.

## What's inside

```text
dev/
├── dist-desktop/   patcher.js, preload.js, vencordDesktop*.js/css  (desktop dev bundle)
├── dist-web/       renderer.js, Vencord.user.js, extension.js      (web dev bundle)
├── extension-chrome-dev.zip / extension-firefox-dev.zip
├── src/userplugins/helloPhoenixDev/index.ts                        (sample — copy it!)
├── install-dev.sh / install-dev.ps1                                (one-command install)
└── README-DEV.md                                                   (this file)
```

Built from Vendicated/Vencord v1.15.22 (`d2ca11f`) with `--dev --standalone`.
Verify: `shasum -a 256 -c SHA256SUMS.txt` (repo root) — dev entries included.
