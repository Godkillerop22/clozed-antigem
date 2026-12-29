<div align="center">

<img src="docs/readme/icon.svg" alt="Clozed Code app icon" width="112">

# Clozed Code

*A full AI coding environment, light enough to carry in your pocket.*

**An independent fork of [AntiGem](https://github.com/antigem/antigem) 2.0.9 (GPL-3.0): Antigravity, Claude Code, OpenCode, Codex and DeepSeek Harness agents, a real Linux terminal, a code editor and a browser the agent can control — all in one Android app — with REA and Craft Anything bundled out of the box.**

[![Kotlin](https://img.shields.io/badge/Kotlin-Jetpack%20Compose-7F52FF?style=flat-square&logo=kotlin&logoColor=white)](https://developer.android.com/jetpack/compose)
[![Go](https://img.shields.io/badge/Bridge-Go-00ADD8?style=flat-square&logo=go&logoColor=white)](https://go.dev)
[![License](https://img.shields.io/badge/License-GPLv3-blue?style=flat-square)](LICENSE)
[![Upstream](https://img.shields.io/badge/based%20on-AntiGem%202.0.9-4c8f5c?style=flat-square)](https://github.com/antigem/antigem)

[Releases](https://github.com/Godkillerop22/clozed-antigem/releases) · [Upstream AntiGem](https://github.com/antigem/antigem) · [What changed](MODIFICATIONS.md) · [Plugin SDK](extension_docs/README.md)

</div>

---

## What is in the box

Everything upstream AntiGem 2.0.9 ships, plus:

- **REA · Reverse Engineering** (`extensions/rea/`) — bundled plugin: install the REA MCP server into the Ubuntu environment straight from Settings → REA, then analyze APKs, installed apps, Flutter, React Native and native code. Scripts and skills ride in the APK; nothing else to download first.
- **Craft Anything** (`extensions/craft-anything/`) — bundled plugin with an installer skill: one command puts the official `craft-anything-cli` 0.7.0 into the Ubuntu proot container (SHA-256-verified download) for studying shipped software and rebuilding it.
- **Skills & MCP** — the full plugin/skill/MCP system of upstream: browser extensions with MCP tools, skill packs, the WebView extension developer preset, and the app-managed Node runtime.
- **Own identity** — installs beside AntiGem, not over it (see the table below).

## App identity & ports

| Build | Package (`-PappId` to override) | Launcher label | Local ports (bridge / hub / browser MCP) |
|---|---|---|---|
| Release | `dev.clozed` | Clozed Code | 1240 / 1241 / 8769 |
| Debug | `clozed.dev` | Clozed Code Dev | 1242 / 1243 / 8770 |
| Upstream AntiGem | `ai.antigem` | AntiGem | 1236 / 1237 / 8767 |

Both apps can stay installed at the same time. Termux-style scripts keep working: the copied Termux packages use the `com.termux.app.*` component names, and environments written for upstream AntiGem (`ai.antigem/...` component and path references) are rewritten automatically on install. If helper commands from an imported **Full environment** misbehave, run `pkg reinstall termux-tools` once (details in `docs/change-package-name-and-icon.md`).

## Install

Grab `ClozedCode-v*.apk` from [Releases](https://github.com/Godkillerop22/clozed-antigem/releases) (built by the release workflow) or from the debug workflow artifacts (`ClozedCode-Debug-*.apk`). First launch walks you through the Linux environment setup; then run the bundled **Craft Anything** installer skill once, and open **Settings → REA** to finish REA setup.

## Build from source

```bash
git clone --recurse-submodules https://github.com/Godkillerop22/clozed-antigem
cd clozed-antigem
./gradlew :app:assembleRelease   # or: ./scripts/build_all_apks.sh --release
```

Debug builds bundle the netcap engine from source; release builds download the pinned published engine (the SHA-256 pin for the upstream `netcap-v1.1.1` files is committed in `netcap/release.json`). GitHub Actions builds both: `build.yml` (debug, every push) and `release.yml` (tags `v*` or manual; needs the `RELEASE_KEYSTORE_BASE64` secret).

## Fair-use notes

- 100% free open-source software under **GPL-3.0** — see [LICENSE](LICENSE) and [NOTICE](NOTICE).
- Based on AntiGem by the AntiGem contributors: https://github.com/antigem/antigem
- This fork does **not** patch, bypass or unlock any paid subscription, license check or premium gating of any app or service. REA and Craft Anything are used exactly as their own licenses allow, only on software you own or are permitted to inspect.
