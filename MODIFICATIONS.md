# Modifications vs upstream AntiGem 2.0.9

Clozed Code starts from the unmodified AntiGem 2.0.9 source (GPL-3.0, `antigem/antigem`, version_code 169). Everything below is what this fork changes. No paid subscription, license check or premium gating of any product is touched.

## Identity (rebrand)

- `app/build.gradle.kts`: per-variant applicationId and launcher label (`dev.clozed` / "Clozed Code" release, `clozed.dev` / "Clozed Code Dev" debug; both exactly 10 bytes like `com.termux`, overridable with `-PappId` and `-PappName`), APK names `ClozedCode-*`, local ports moved to 1240/1241/8769 (release) and 1242/1243/8770 (debug) so the app runs beside AntiGem.
- `termux-am-build/build.gradle.kts`: the embedded `am` APK is built with the host build's package name instead of a hardcoded one.
- Labels and user-visible strings rebranded (`strings.xml`, `i18n/en.json`, updater/donate/settings links → this repository), `version.json` changelog rewritten for the fork; the Android namespace and all internal `ai.antigem.*` code identifiers stay (upstream convention, keeps the diff minimal).

## Termux compatibility (package rename)

- `TermuxRelocation`: keeps the `.app.` suffix when rewriting `com.termux` references (so the component class names Termux scripts expect survive), and rewrites legacy `ai.antigem` / `dev.clozed` package-name uses (paths, `pkg/cls` component strings, bare package arguments) when installing environments written for upstream.
- New legacy shims under `app/src/main/java/ai/antigem/app/` (`TermuxService`, `TermuxOpenActivity` + `TermuxUrlOpenActivity`, `TermuxOpenReceiver`, `TermuxSystemReceiver`) plus manifest entries with the matching action filters, so scripts written for upstream AntiGem keep working, and the `com.termux.app.*` shims serve fresh Termux packages. `AntiGemService` and `TermuxSystemReceiver` accept both action families.

## Bundled plugins

- `extensions/rea/` — REA (github.com/morluto/rea) skill pack and setup scripts, bundled into the APK (`bundleBrowserExtensions`); `ReaManager.DEFAULT_SOURCE` points at this repository (`Godkillerop22/clozed-antigem@main`, `extensions/rea/skills/rea/scripts`), and Settings → REA's manual-setup card uses the same fallback.
- `extensions/craft-anything/` — Craft Anything installer skill (downloads the official 0.7.0 CLI into the Ubuntu proot container, SHA-256-verified).

## CI, releases and docs

- `.github/workflows/build.yml` (debug APK) and `release.yml` (tag/manual release, keystore from the `RELEASE_KEYSTORE_BASE64` secret) replace the upstream workflows; `netcap/release.json` commits the SHA-256 pin of upstream's published `netcap-v1.1.1` engine files so release builds work without publishing binaries.
- Upstream website/issue-template/FUNDING workflows removed; `README.md` rewritten, `NOTICE` and this file added, `oops.md` (upstream crash-analysis note) and the unused `app/src/{debug,beta}` label resources removed; `docs/change-package-name-and-icon.md` keeps the upstream guide with a fork note.

## Unchanged on purpose

- Rootfs, render bundle, mini apps, X11 build and netcap release assets keep downloading from upstream AntiGem's published, SHA-256-pinned releases (they exist there; forking the ~400 MB rootfs adds nothing).
- All agents, the browser, skills/MCP runtime, terminal, Teams, Jarvis and every other upstream feature are unchanged.
