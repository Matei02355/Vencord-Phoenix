# Publishing guide — fork + PR to Vencord/Installer + Release binaries

This folder (`publish/Vencord-Phoenix/`) is a clean, push-ready copy of the
release: Installer fork source + docs + CI. It deliberately contains **no
binaries** — GitHub rejects files over 100 MB in `git`, and the Phoenix zips
are 240–400 MB each. Binaries go on a **GitHub Release** instead.

> ⚠️ You are not logged into GitHub yet (`gh auth status` says so). Step 1 fixes that.

## The two tracks (do both, in this order)

| Track | What | Where the binaries live |
|---|---|---|
| **A. Your repo + Release** | `you/Vencord-Phoenix` with this source; binaries attached to the `v1.0.0` Release | Release assets (this folder's `release/` on disk) |
| **B. Upstream PR** | Fork of `Vencord/Installer`; PR proposes the Phoenix changes for review/merge | Nowhere — PRs are source-only, by design |

You picked **B + Release assets**. Track A is also needed: it's where the
Release (and therefore the downloadable binaries) lives, and your fork
branches from it. Think of it as: your repo = home base + downloads; the PR =
contribution upstream.

---

## Track A — your repo + Release with the binaries

```sh
# 0. One-time login (opens browser; pick HTTPS + login with a web browser).
#    NEVER paste a token anywhere else.
gh auth login

# 1. Create the repo and push this staged folder.
cd publish/Vencord-Phoenix
gh repo create Vencord-Phoenix --public --source=. --remote=origin --push \
  --description "Vencord for Discord's native Rust Phoenix client: Phoenix-aware Installer + patched Phoenix builds for Windows/macOS/Linux"

# 2. (Optional but recommended) turn on the full-build workflow first push checks.
#    The repo's .github/workflows/build.yml triggers on tags / manual dispatch.

# 3. Create the v1.0.0 Release and attach EVERYTHING from the local release/ folder.
gh release create v1.0.0 \
  --title "Vencord-Phoenix v1.0.0" \
  --notes-file RELEASE_NOTES.md \
  release/phoenix/*.zip \
  release/installer/VencordInstallerCli-* \
  release/installer/VencordInstaller-darwin-arm64.zip \
  release/installer/VencordInstallerGui-darwin-universal \
  release/vencord/extension-chrome.zip \
  release/vencord/extension-firefox.zip \
  release/vencord/dist-web/Vencord.user.js \
  release/SHA256SUMS.txt \
  release/README-INSTALL.md
```

> The glob above uses the **top-level** `release/` folder (next to
> `vencord-phoenix/`), which holds the real binaries. If your shell is
> already inside `publish/Vencord-Phoenix/`, point at
> `../../release/phoenix/*.zip` etc., or just run step 3 from the workspace
> root. Check with `ls release/phoenix/` before uploading — empty = wrong dir.

Manual alternative (no CLI): github.com → New repository → name
`Vencord-Phoenix` → upload/push files → Releases → Draft a new release →
tag `v1.0.0` → drag the zips in → Publish.

**Verify:** open your repo → Releases → `v1.0.0` → all assets listed, sizes
match `SHA256SUMS.txt` (`shasum -a 256 -c SHA256SUMS.txt`).

---

## Track B — fork + pull request to Vencord/Installer

Your Phoenix commit already exists locally (`85c2bfe` in
`vencord-phoenix/Installer`). Push it to **your fork**, then open the PR:

```sh
# 1. Fork upstream into your account (one time).
gh repo fork Vencord/Installer --clone=false

# 2. Point your local Installer clone at your fork and push your branch.
cd vencord-phoenix/Installer
git remote add fork https://github.com/<YOUR-USERNAME>/Installer.git
git checkout -b phoenix-support
git push fork phoenix-support

# 3. Open the PR against Vencord/Installer:main.
gh pr create \
  --repo Vencord/Installer \
  --base main --head <YOUR-USERNAME>:phoenix-support \
  --title "Add Discord Phoenix (Rust) support: detection + --phoenix flow" \
  --body-file ../../PULL_REQUEST_BODY.md
```

Web alternative: push the branch, then open
`https://github.com/Vencord/Installer/compare/main...<YOU>:phoenix-support`
→ "Create pull request".

> Replace `<YOUR-USERNAME>` with your GitHub username (check:
> `gh api user --jq .login`).

### PR etiquette — what maintainers will look for

- **Keep the diff focused.** Your commit is ~1,400 lines, mostly the embedded
  patcher. Expect questions on embedding 20 TypeScript files. Be ready to
  split: PR1 = detection + guards only (small, easy yes), PR2 = `--phoenix`
  flow. A smaller first PR merges much faster.
- **No binaries in the PR.** Ever. Link your Release for those.
- **Tests:** mention `go test -tags cli -run Phoenix` (5/5 pass) and
  `go vet` clean on all targets.
- **License:** GPL-3.0 is already respected; the embedded patcher keeps its
  ISC notice inside `phoenixpatcher/`.
- **Expect changes requested.** That's normal — push fixes to the same branch
  (`git push fork phoenix-support`) and the PR updates automatically.
- **Don't ping repeatedly.** One polite follow-up after a week is fine.
  Merging is the maintainers' call; your Release works regardless.

---

## What NOT to do

- ❌ `git add release/phoenix/*.zip` — will fail at 240 MB+ and bloats history forever. `.gitignore` already blocks it.
- ❌ Commit `node_modules/`, `.gopath/`, `dist/`, `.gocache/` (~500 MB of junk in the old tree).
- ❌ Push the nested `Vencord/` + `DiscordPhoenixPatcher/` clones as-is — they have their own histories/remotes. The publish repo references them as upstreams instead.
- ❌ Paste tokens/keys into chat, PRs, or commits. `gh auth login` handles credentials safely.

## After publishing

1. Put the Release URL in the PR body + your repo README ("Downloads: Releases → v1.0.0").
2. CI: Actions tab → workflow_dispatch with `phoenix: true` rebuilds everything and (on tag push) attaches fresh assets automatically.
3. Future versions: bump tag (`git tag v1.0.1 && git push origin v1.0.1`) — the workflow does the rest.
