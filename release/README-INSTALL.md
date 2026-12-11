# Installing — pick your platform

## 1. Patched Discord Phoenix (the new native Rust client)

Download the zip matching your machine from `phoenix/`, unzip, run:

| OS / arch | File | Run this inside |
|---|---|---|
| macOS Apple Silicon | `phoenix/discord-phoenix-osx-arm64.zip` | `Discord Development.app` |
| macOS Intel | `phoenix/discord-phoenix-osx-x64.zip` | `Discord Development.app` |
| Windows x64 | `phoenix/discord-phoenix-win-x64.zip` | `DiscordDevelopment.exe` |
| Windows ARM64 | `phoenix/discord-phoenix-win-arm64.zip` | `DiscordDevelopment.exe` |
| Linux x64 | `phoenix/discord-phoenix-linux-x64.zip` | `bin/DiscordDevelopment` |
| Linux ARM64 | `phoenix/discord-phoenix-linux-arm64.zip` | `bin/DiscordDevelopment` |

- **macOS:** the patch breaks Discord's code signature. First launch:
  right-click the app → Open → Open. Or in Terminal:
  `xattr -dr com.apple.quarantine "Discord Development.app"`
- **Windows:** SmartScreen may warn ("unknown publisher") — it's unsigned
  because it was patched. Click "More info" → "Run anyway".
- Experiments are pre-enabled (Settings → Experiments). Phoenix has **no
  Vencord JS plugins** — it's a native Rust app. For plugins use §2 or §3.

Alternative — let the Installer fetch+patch it for you (Node.js ≥ 22 needed):

```powershell
# Windows (PowerShell)
.\installer\VencordInstallerCli-windows-amd64.exe --phoenix
```

```sh
# macOS / Linux
./installer/VencordInstallerCli-darwin-arm64 --phoenix        # macOS arm64
./installer/VencordInstallerCli-linux-amd64 --phoenix         # Linux x64
# extras: --phoenix-output PATH   --phoenix-no-experiments   --phoenix-launch
```

## 2. Classic Vencord on Electron Discord (all 300+ plugins)

For the classic Discord app with full Vencord:

```sh
# macOS
./installer/VencordInstallerCli-darwin-arm64 --install
# Windows
.\installer\VencordInstallerCli-windows-amd64.exe --install
# Linux
./installer/VencordInstallerCli-linux-amd64 --install
```

Close Discord first if asked. If your Discord is Phoenix, the installer
tells you (instead of failing weirdly) and suggests `--phoenix` above —
install the classic Discord build from discord.com to use this path, or
just use §1/§3. GUI (macOS): unzip `installer/VencordInstaller-darwin-arm64.zip`.

## 3. Vencord in any browser (no Discord install needed)

- **Chrome/Edge/Brave:** unzip `vencord/extension-chrome.zip` →
  chrome://extensions → Developer mode → Load unpacked.
- **Firefox:** unzip `vencord/extension-firefox.zip` →
  about:debugging → This Firefox → Load Temporary Add-on.
- **Userscript:** install `vencord/dist-web/Vencord.user.js` in
  Violentmonkey/Tampermonkey, open discord.com/app.

Works identically on Windows, macOS and Linux.

## Verify your download

```sh
shasum -a 256 -c SHA256SUMS.txt        # macOS/Linux
# Windows PowerShell: Get-FileHash <file> -Algorithm SHA256
```

Client mods break Discord's ToS — use at your own risk.
