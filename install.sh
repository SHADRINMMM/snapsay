#!/bin/sh
# Snapsay installer for macOS. Source: https://github.com/SHADRINMMM/snapsay
#
#   Install or update:  curl -fsSL https://raw.githubusercontent.com/SHADRINMMM/snapsay/main/install.sh | sh
#   Uninstall:          curl -fsSL https://raw.githubusercontent.com/SHADRINMMM/snapsay/main/install.sh | sh -s -- --uninstall
#
# What it does: downloads Snapsay.zip from the latest GitHub release, puts Snapsay.app in ~/Applications,
# and adds the Snapsay hook to ~/.claude/settings.json (a copy of the old file is kept next to it).
# No sudo, nothing outside your home folder.
set -eu

URL="${SNAPSAY_URL:-https://github.com/SHADRINMMM/snapsay/releases/latest/download/Snapsay.zip}"
APPS="$HOME/Applications"
APP="$APPS/Snapsay.app"
BIN="$APP/Contents/MacOS/Snapsay"

say() { printf '%s\n' "$*"; }
fail() { printf 'Snapsay: %s\n' "$*" >&2; exit 1; }

[ "$(uname -s)" = Darwin ] || fail "Snapsay runs on macOS only."

# Quit only the copy in ~/Applications, never anything else.
quit_running() {
  pkill -f "$BIN" 2>/dev/null || true
  i=0
  while pgrep -f "$BIN" >/dev/null 2>&1 && [ "$i" -lt 50 ]; do sleep 0.1; i=$((i + 1)); done
}

uninstall() {
  if [ -x "$BIN" ]; then
    "$BIN" --uninstall-hook || true
    [ "${SNAPSAY_KEEP_LOGIN_ITEM:-}" = 1 ] || "$BIN" --login-item off >/dev/null 2>&1 || true
  fi
  quit_running
  rm -rf "$APP"
  say "Snapsay is removed."
  say "Your captures stay where they were (by default ~/Pictures/Snapsay)."
  say "To also forget its settings and screen permission:"
  say "  defaults delete com.snapsay.mac; tccutil reset ScreenCapture com.snapsay.mac"
}

install() {
  version=$(sw_vers -productVersion)
  major=${version%%.*}
  [ "$major" -ge 13 ] || fail "Snapsay needs macOS 13 or later. This Mac has $version."

  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  say "Downloading Snapsay..."
  curl -fsSL "$URL" -o "$tmp/Snapsay.zip" || fail "download failed: $URL"
  ditto -x -k "$tmp/Snapsay.zip" "$tmp" || fail "can't unpack the download."
  [ -x "$tmp/Snapsay.app/Contents/MacOS/Snapsay" ] || fail "the download has no Snapsay.app inside."

  quit_running
  mkdir -p "$APPS"
  rm -rf "$APP"
  ditto "$tmp/Snapsay.app" "$APP"
  find "$APP" -exec xattr -d com.apple.quarantine {} + >/dev/null 2>&1 || true  # only if the zip came via a browser

  if command -v claude >/dev/null 2>&1 || [ -d "${CLAUDE_CONFIG_DIR:-$HOME/.claude}" ]; then
    "$BIN" --install-hook || say "Couldn't add the Claude Code hook. See https://github.com/SHADRINMMM/snapsay#claude-code"
  else
    say "Claude Code not found, so no hook was added. After you install it, run:"
    say "  ~/Applications/Snapsay.app/Contents/MacOS/Snapsay --install-hook"
  fi

  [ "${SNAPSAY_NO_OPEN:-}" = 1 ] || open "$APP"
  say ""
  say "$("$BIN" --version) is installed in ~/Applications and runs in the menu bar."
  say "1. Press Option-Shift-Command-4 and select an area."
  say "2. macOS asks once for Screen Recording. Allow it, then capture again."
  say "3. Type a comment and press Return: it goes to the Claude Code session you typed in last."
  say "A session shows up in Snapsay after you send a message in it."
}

case "${1:-}" in
  --uninstall) uninstall ;;
  ""|--install) install ;;
  *) fail "unknown option $1 (use --uninstall or nothing)" ;;
esac
