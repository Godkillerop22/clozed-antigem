---
name: craft-anything
description: Study shipped software (websites, apps, APKs, Electron/JS, native binaries, firmware) with the Craft Anything CLI in Clozed Code's Ubuntu environment, and rebuild or verify your own version. Use for reverse-engineering or "how does this app/site work" tasks when the user mentions Craft Anything or ArtCraft.
---

# Craft Anything (CLI)

Craft Anything 0.7.0 runs in Clozed Code's Ubuntu 24.04 environment (the `ubuntu` proot-distro container) at
`/usr/local/bin/craft-anything-cli`. A host wrapper is on the terminal PATH: run `craft-anything-cli ...` from the
normal terminal; it enters Ubuntu automatically and returns the CLI output. Only analyze software the user owns or is
permitted to inspect.

## First run or repair (fresh installs)

The APK bundles this plugin's skill and installer, not the 70 MB CLI binary. If `craft-anything-cli` is not found or
`doctor` is not healthy, run the bundled installer once from the app's terminal:

```bash
bash "$PREFIX/../browser-extensions/craft-anything/skills/craft-anything/scripts/install-craft-anything.sh"
```

- `$PREFIX` is the app's Termux prefix (for example `/data/data/dev.clozed/files/usr`). If it is empty, locate the
  script with `find /data/data/*/files/browser-extensions -name install-craft-anything.sh 2>/dev/null` and run it
  with `bash`.
- The installer is idempotent. It installs `proot-distro` and the Ubuntu container if they are missing (several
  hundred MB), downloads `craft-anything-0.7.0-linux-<arch>.tar.gz` from
  https://github.com/storytold/craft-anything/releases/tag/v0.7.0, verifies its SHA-256, extracts it into Ubuntu's
  `/opt`, creates the wrapper in `$PREFIX/bin`, and registers the skill/MCP entry for OpenCode inside Ubuntu.
- Flags: `--check` also runs `craft-anything-cli doctor`; `--force` re-downloads and replaces the CLI.
- Needs network access and roughly 300 MB free (more if Ubuntu itself has to be installed). If Ubuntu is missing and
  storage is tight, tell the user what is needed before starting.
- If `proot-distro install ubuntu` or `pkg install` fails, show the error and ask the user to retry from the terminal.
- Never install system packages silently unless it is needed for this CLI and the user asked for Craft Anything.

## Quick checks

- `craft-anything-cli --version` — should print `craft-anything-cli 0.7.0`.
- `craft-anything-cli doctor` — checks the install and MCP self-test (expect `"healthy": true`).
- `craft-anything-cli commands` — list every tool subcommand; `craft-anything-cli <tool> --help` shows options.
- Use `--format json` (before the tool name) for compact machine-readable output, or `--project <folder>.cany` to keep
  evidence, findings and the journal in one project folder.
- Paths passed to the CLI may use `/data/user/0/<pkg>/...` or `/storage/emulated/0/...`; the wrapper translates them to
  the `/data/data/<pkg>/...` and `/sdcard/...` paths visible inside Ubuntu.

## Clean room vs Deep mode

The default is **Clean room**: tools that read the target's code/files/page source are refused with
`clean_room`. If the user asks you to inspect/decompile/analyze the target, pass `--deep` on the CLI
(or run `craft-anything-cli settings set deep_mode true` once). Static analysis never runs the target.

## Typical workflow

1. Open the target: `craft-anything-cli --project /path/task.cany --deep core-target-open /path/to/target`
   (APK, ZIP, ELF, app bundle, JS bundle, folder, or URL with the web tools).
2. Inspect: `craft-anything-cli --project /path/task.cany --deep commands` to see available tools, then call
   `core-targets-list`, `core-session-show`, `core-evidence-show`, format/native/Android/JS tools as needed.
3. Keep a record with `core-brief-write`, `core-plan-update`, `core-finding-record`, `core-handoff-write`
   when doing a long investigation.
4. Output can be large: prefer summaries/pages (`offset`/`limit`) or read the `.cany` evidence through the CLI.
5. `rebuild` starts a separate coding agent and is not needed when you can edit the project yourself with normal tools;
   for rebuilding, study first, then write the new project and compare against the original.
6. Tools that run the target or change a device need the user's explicit consent (`--allow-run` only after asking).

## REA vs Craft Anything

- **REA**: evidence-first decompilation and static analysis with MCP tools. The bundled `rea` plugin has the REA
  skill and scripts; install its launcher/tool groups from **Settings → REA** (or run `rea-setup.sh` after setup files
  are downloaded) and connect `rea-mcp` if `rea-mcp` tools are missing.
- **Craft Anything**: broader study, archive/JS/native/firmware tooling, `.cany` project memory, and rebuild comparison.
- If the user names one, use that one; otherwise pick the better fit. You may use both on the same target.
