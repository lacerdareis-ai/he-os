#!/bin/bash
# HE-OS installer for macOS.
# Usage:  curl -fsSL https://raw.githubusercontent.com/lacerdareis-ai/he-os/main/install.sh | bash
#
# The HE-OS package in the GitHub release is encrypted (AES-256).
# Only someone with a valid install key can decrypt and install it.

set -euo pipefail

REPO="${HEOS_REPO:-lacerdareis-ai/he-os}"
INSTALL_DIR="${HEOS_DIR:-$HOME/HE-OS}"
BASE_URL="${HEOS_BASE_URL:-https://github.com/$REPO/releases/latest/download}"

bold() { printf '\033[1m%s\033[0m\n' "$*"; }
fail() { printf '\n\033[31mError:\033[0m %s\n' "$*" >&2; exit 1; }

# 1. Checks --------------------------------------------------------------
[ "$(uname -s)" = "Darwin" ] || fail "HE-OS installs on macOS only."
command -v curl    >/dev/null || fail "curl is missing."
command -v openssl >/dev/null || fail "openssl is missing."
command -v tar     >/dev/null || fail "tar is missing."

sha256() { if command -v shasum >/dev/null; then shasum -a 256 "$1"; else sha256sum "$1"; fi | awk '{print $1}'; }

echo
bold "HE-OS installer"
echo "You need the install key you were given. It looks like HEOS-1-XXXX-XXXX-..."
echo

# 2. Ask for the key (read from the keyboard even when piped from curl) --
KEY=""
if [ -n "${HEOS_KEY:-}" ]; then
  KEY="$HEOS_KEY"
else
  printf "Install key: "
  read -r -s KEY < /dev/tty || fail "Could not read the key."
  echo
fi
KEY="$(printf '%s' "$KEY" | tr -d '[:space:]' | tr '[:lower:]' '[:upper:]')"

case "$KEY" in
  HEOS-[0-9]*-*) ;;
  *) fail "That is not a valid HE-OS key." ;;
esac
SLOT="$(printf '%s' "$KEY" | cut -d- -f2)"

# 3. Download the encrypted package for this key -------------------------
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading HE-OS..."
curl -fsSL "$BASE_URL/he-os-$SLOT.enc" -o "$TMP/he-os.enc" \
  || fail "This key is not valid or has been turned off."
curl -fsSL "$BASE_URL/SHA256SUMS" -o "$TMP/SHA256SUMS" \
  || fail "Could not download the checksum file."

# 4. Decrypt -------------------------------------------------------------
echo "Unlocking with your key..."
if ! openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -md sha256 \
       -in "$TMP/he-os.enc" -out "$TMP/he-os.tar.gz" -pass fd:3 3<<<"$KEY" 2>/dev/null; then
  fail "Wrong key. HE-OS was not installed."
fi

EXPECTED="$(awk '$2=="he-os.tar.gz"{print $1}' "$TMP/SHA256SUMS")"
ACTUAL="$(sha256 "$TMP/he-os.tar.gz")"
[ -n "$EXPECTED" ] && [ "$EXPECTED" = "$ACTUAL" ] || fail "Wrong key, or the download is damaged. HE-OS was not installed."

# 5. Install -------------------------------------------------------------
if [ -e "$INSTALL_DIR" ]; then
  BACKUP="$INSTALL_DIR.backup-$(date +%Y%m%d-%H%M%S)"
  echo "An existing HE-OS folder was found. Moving it to $BACKUP"
  mv "$INSTALL_DIR" "$BACKUP"
fi
mkdir -p "$INSTALL_DIR"
tar -xzf "$TMP/he-os.tar.gz" -C "$INSTALL_DIR"

# Keep the old settings if this is an update.
if [ -n "${BACKUP:-}" ]; then
  [ -f "$BACKUP/.env" ]  && cp "$BACKUP/.env" "$INSTALL_DIR/.env"
  [ -d "$BACKUP/brand" ] && rm -rf "$INSTALL_DIR/brand" && cp -R "$BACKUP/brand" "$INSTALL_DIR/brand"
fi

echo
bold "HE-OS is installed in $INSTALL_DIR"
echo

# 6. First-time setup ----------------------------------------------------
if [ -f "$INSTALL_DIR/.env" ] && [ -f "$INSTALL_DIR/brand/brand-profile.md" ]; then
  echo "Your previous settings were kept. To run setup again: bash \"$INSTALL_DIR/setup/onboard.sh\""
else
  bash "$INSTALL_DIR/setup/onboard.sh" < /dev/tty
fi
