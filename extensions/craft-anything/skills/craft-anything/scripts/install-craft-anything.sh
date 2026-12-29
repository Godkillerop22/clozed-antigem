#!/data/data/com.termux/files/usr/bin/bash
# Clozed Code (AntiGem-based): install Craft Anything CLI 0.7.0 inside the Ubuntu proot-distro container.
#
#   bash install-craft-anything.sh            install or repair (idempotent)
#   bash install-craft-anything.sh --force    re-download and reinstall the CLI
#   bash install-craft-anything.sh --check    also run `craft-anything-cli doctor` at the end
#
# Works for any 10-byte app package ID (dev.clozed release, clozed.dev debug, ...): paths are derived from this
# script's location or from $PREFIX, never hard-coded.
set -euo pipefail

VERSION="0.7.0"
FORCE=0
CHECK=0
for arg in "$@"; do
  case "$arg" in
    --force|-f) FORCE=1 ;;
    --check) CHECK=1 ;;
    -h|--help)
      sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *) printf 'Unknown option: %s (try --help)\n' "$arg" >&2; exit 2 ;;
  esac
done

say() { printf '==> %s\n' "$*"; }
ok() { printf '✓ %s\n' "$*"; }
warn() { printf '! %s\n' "$*" >&2; }
die() { printf '✗ %s\n' "$*" >&2; exit 1; }

# --- locate the app's Termux prefix -----------------------------------------------------------------------------
# This script ships in the plugin:
#   <files>/browser-extensions/craft-anything/skills/craft-anything/scripts/install-craft-anything.sh
# and <files>/usr is the Termux prefix. $PREFIX wins when it is set to a working Termux prefix.
SELF_DIR="$(cd "$(dirname "$0")" 2>/dev/null && pwd || true)"
PREFIX_RESOLVED=""
if [ -n "${PREFIX:-}" ] && [ -x "$PREFIX/bin/bash" ]; then
  PREFIX_RESOLVED="$PREFIX"
elif [ -n "$SELF_DIR" ] && [ -x "$SELF_DIR/../../../../../usr/bin/bash" ]; then
  PREFIX_RESOLVED="$(cd "$SELF_DIR/../../../../../usr" && pwd)"
elif [ -x /data/data/dev.clozed/files/usr/bin/bash ]; then
  PREFIX_RESOLVED=/data/data/dev.clozed/files/usr
fi
[ -n "$PREFIX_RESOLVED" ] || die "Could not find the Termux prefix. Run this script from the app's terminal (with PREFIX set)."
PREFIX="$PREFIX_RESOLVED"
export PREFIX
FILES_DIR="$(dirname "$PREFIX")"
export HOME="${HOME:-$FILES_DIR/home}"

say "App prefix: $PREFIX"

# --- host tools ------------------------------------------------------------------------------------------------
command -v curl >/dev/null 2>&1 || die "curl is missing. Run: pkg install -y curl"
command -v tar >/dev/null 2>&1 || die "tar is missing. Run: pkg install -y tar"

# --- proot-distro and the Ubuntu container ---------------------------------------------------------------------
if ! command -v proot-distro >/dev/null 2>&1; then
  if command -v pkg >/dev/null 2>&1; then
    say "proot-distro is missing; installing it with pkg..."
    pkg install -y proot-distro || die "Could not install proot-distro. Run 'pkg install -y proot-distro', then run this script again."
  else
    die "proot-distro is missing. Run 'pkg install -y proot-distro' in the terminal, then run this script again."
  fi
fi

ROOTFS=""
for candidate in \
  "$PREFIX/var/lib/proot-distro/containers/ubuntu/rootfs" \
  "$PREFIX/var/lib/proot-distro/installed-rootfs/ubuntu"; do
  if [ -d "$candidate" ]; then ROOTFS="$candidate"; break; fi
done
if [ -z "$ROOTFS" ]; then
  say "The Ubuntu container is not installed yet; installing it with proot-distro (downloads a few hundred MB)..."
  proot-distro install ubuntu || die "Could not install Ubuntu. Run 'proot-distro install ubuntu' in the terminal, then run this script again."
  for candidate in \
    "$PREFIX/var/lib/proot-distro/containers/ubuntu/rootfs" \
    "$PREFIX/var/lib/proot-distro/installed-rootfs/ubuntu"; do
    if [ -d "$candidate" ]; then ROOTFS="$candidate"; break; fi
  done
fi
[ -n "$ROOTFS" ] && [ -d "$ROOTFS" ] || die "Ubuntu rootfs was not found after proot-distro install ubuntu."
ok "Ubuntu rootfs: $ROOTFS"

# --- CPU architecture and pinned download ----------------------------------------------------------------------
CPU="$(uname -m)"
case "$CPU" in
  aarch64|arm64)
    CA_ARCH="aarch64"
    CA_SHA256="6578e92a0749ddef28a97eac93f7a52d73e8599932b34c9c0a0b0c91a3d0c6a9"
    ;;
  x86_64|amd64)
    CA_ARCH="x86_64"
    CA_SHA256="841e9967166df83413f03642c367716fd3f0f0175d5b3dc8617d5e79502b9df5"
    ;;
  *)
    die "Unsupported CPU '$CPU': Craft Anything $VERSION binaries exist for aarch64 and x86_64 only." ;;
esac

INSTALL_DIR="/opt/craft-anything-$VERSION-linux-$CA_ARCH"
URL="https://github.com/storytold/craft-anything/releases/download/v$VERSION/craft-anything-$VERSION-linux-$CA_ARCH.tar.gz"

# --- install the CLI inside Ubuntu (idempotent) ----------------------------------------------------------------
if [ "$FORCE" -eq 0 ] && [ -x "$ROOTFS$INSTALL_DIR/bin/craft-anything-cli" ]; then
  ok "Craft Anything $VERSION is already installed at $INSTALL_DIR (use --force to reinstall)"
else
  command -v sha256sum >/dev/null 2>&1 || die "sha256sum is missing. Run: pkg install -y coreutils"
  TMP_DIR="$ROOTFS/tmp"
  mkdir -p "$TMP_DIR" "$ROOTFS/opt" "$ROOTFS/usr/local/bin"
  TGZ="$TMP_DIR/craft-anything-$VERSION-linux-$CA_ARCH.tar.gz"
  PART="$TGZ.part"
  EXTRACT="$TMP_DIR/craft-anything-extract.$$"
  cleanup() { rm -rf "$PART" "$EXTRACT"; }
  trap cleanup EXIT

  say "Downloading Craft Anything $VERSION ($CA_ARCH, about 70 MB)..."
  curl -fL --retry 3 --retry-delay 2 --connect-timeout 20 -o "$PART" "$URL" \
    || die "Download failed: $URL (check the connection and free storage, then run this script again)."

  say "Verifying SHA-256..."
  ACTUAL="$(sha256sum "$PART" | awk '{print $1}')"
  if [ "$ACTUAL" != "$CA_SHA256" ]; then
    die "SHA-256 mismatch for $URL (got $ACTUAL, expected $CA_SHA256). Refusing to install."
  fi
  ok "Checksum matches"

  say "Extracting into Ubuntu..."
  rm -rf "$EXTRACT"
  mkdir -p "$EXTRACT"
  tar -xzf "$PART" -C "$EXTRACT" || die "Could not extract the Craft Anything archive."
  CLI_FILE="$(find "$EXTRACT" -maxdepth 4 -type f -path '*/bin/craft-anything-cli' | head -n 1 || true)"
  [ -n "$CLI_FILE" ] || die "Unexpected archive layout: bin/craft-anything-cli was not found."
  TOP_DIR="$(dirname "$(dirname "$CLI_FILE")")"
  [ -x "$TOP_DIR/bin/craft-anything-cli" ] || [ -f "$TOP_DIR/bin/craft-anything-cli" ] || die "Unexpected archive layout: $TOP_DIR"
  [ -d "$TOP_DIR/share" ] || [ -d "$(dirname "$TOP_DIR")/share" ] || [ -d "$TOP_DIR/../share" ] || warn "No share/ folder in the archive; continuing."

  rm -rf "$ROOTFS$INSTALL_DIR"
  mv "$TOP_DIR" "$ROOTFS$INSTALL_DIR"
  chmod 755 "$ROOTFS$INSTALL_DIR/bin/"* 2>/dev/null || true
  rm -rf "$EXTRACT" "$PART"
  trap - EXIT
  ok "Extracted to $INSTALL_DIR"
fi

# Make the commands reachable inside Ubuntu (absolute symlink targets resolve inside the proot container).
ln -sfn "$INSTALL_DIR/bin/craft-anything-cli" "$ROOTFS/usr/local/bin/craft-anything-cli"
ln -sfn "$INSTALL_DIR/bin/craft-anything" "$ROOTFS/usr/local/bin/craft-anything"
ok "Linked /usr/local/bin/craft-anything-cli and /usr/local/bin/craft-anything inside Ubuntu"

# --- host wrapper: `craft-anything-cli` in the Termux PATH ------------------------------------------------------
# Enters Ubuntu with proot-distro and translates Android /data/user/0 and /storage/emulated/0 paths to the
# /data/data and /sdcard paths visible inside Ubuntu.
WRAPPER="$PREFIX/bin/craft-anything-cli"
say "Writing host wrapper $WRAPPER..."
cat > "$WRAPPER.tmp" <<WRAPPER_EOF
#!$PREFIX/bin/bash
# Generated by install-craft-anything.sh (Clozed Code / AntiGem). Runs Craft Anything CLI inside the Ubuntu container.
# Safe to re-run: edit the installer, not this file.
PREFIX="\${PREFIX:-$PREFIX}"
export PREFIX
args=()
for a in "\$@"; do
  a="\${a//\\/data\\/user\\/0\\//\\/data\\/data\\/}"
  a="\${a//\\/storage\\/emulated\\/0\\//\\/sdcard\\/}"
  args+=("\$a")
done
pwd="\${PWD//\\/data\\/user\\/0\\//\\/data\\/data\\/}"
pwd="\${pwd//\\/storage\\/emulated\\/0\\//\\/sdcard\\/}"
exec "\$PREFIX/bin/proot-distro" login ubuntu -- /usr/bin/env PATH=/usr/local/bin:/opt/node/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin /bin/sh -c 'cd "\$1" 2>/dev/null || cd /root; shift; exec /usr/local/bin/craft-anything-cli "\$@"' craft-anything-cli "\$pwd" "\${args[@]}"
WRAPPER_EOF
chmod 755 "$WRAPPER.tmp"
mv -f "$WRAPPER.tmp" "$WRAPPER"
ok "Host wrapper ready: $WRAPPER"

# --- optional: register the skill + MCP entry for OpenCode running inside Ubuntu --------------------------------
say "Registering Craft Anything's skill and MCP entry inside Ubuntu (best effort)..."
"$PREFIX/bin/proot-distro" login ubuntu -- /usr/bin/env PATH=/usr/local/bin:/opt/node/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
  /bin/sh -c '/usr/local/bin/craft-anything-cli setup --client opencode -y >/dev/null 2>&1 || true' || true

# --- verify ----------------------------------------------------------------------------------------------------
say "Checking the CLI..."
cmd=("$WRAPPER" --version)
if [ "$CHECK" -eq 1 ]; then
  set +e
  "$WRAPPER" --version
  VER_STATUS=$?
  "$WRAPPER" doctor
  DOC_STATUS=$?
  set -e
  [ "$VER_STATUS" -eq 0 ] && ok "craft-anything-cli --version works" || die "craft-anything-cli --version failed (exit $VER_STATUS)"
  [ "$DOC_STATUS" -eq 0 ] && ok "craft-anything-cli doctor passed" || die "craft-anything-cli doctor failed (exit $DOC_STATUS)"
else
  set +e
  "$WRAPPER" --version
  VER_STATUS=$?
  set -e
  [ "$VER_STATUS" -eq 0 ] && ok "Craft Anything $VERSION installed. Run 'craft-anything-cli doctor' to self-test." \
    || die "Install finished but 'craft-anything-cli --version' failed (exit $VER_STATUS). Run 'proot-distro login ubuntu' and check /opt/craft-anything-$VERSION-linux-$CA_ARCH."
fi
