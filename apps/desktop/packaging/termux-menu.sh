#!/usr/bin/env bash
# Copyright (C) 2026 Waseem Anjum <https://fabwaseem.com>
# SPDX-License-Identifier: AGPL-3.0-only

# Puts the desktop app and its icon in the current user's application menu.
# Takes the path to the built binary; defaults to the release build.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
binary=${1:-"$here/../src-tauri/target/release/prowess-desktop"}
icons="$here/../src-tauri/icons"
if ! test -x "$binary"; then
  echo "error: $binary is not executable; build it first (see apps/desktop/README.md)" >&2
  exit 1
fi
binary=$(realpath "$binary")

data=${XDG_DATA_HOME:-"$HOME/.local/share"}
install -d "$data/applications" \
  "$data/icons/hicolor/32x32/apps" "$data/icons/hicolor/64x64/apps" \
  "$data/icons/hicolor/128x128/apps" "$data/icons/hicolor/256x256/apps" \
  "$data/icons/hicolor/512x512/apps"
install -m 644 "$icons/32x32.png" "$data/icons/hicolor/32x32/apps/prowess.png"
install -m 644 "$icons/64x64.png" "$data/icons/hicolor/64x64/apps/prowess.png"
install -m 644 "$icons/128x128.png" "$data/icons/hicolor/128x128/apps/prowess.png"
install -m 644 "$icons/128x128@2x.png" "$data/icons/hicolor/256x256/apps/prowess.png"
install -m 644 "$icons/icon.png" "$data/icons/hicolor/512x512/apps/prowess.png"

exec_path=${binary//\\/\\\\}
exec_path=${exec_path//\"/\\\"}
exec_path=${exec_path//\$/\\\$}
exec_path=${exec_path//%/%%}
entry="$data/applications/prowess.desktop"
cat >"$entry" <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=Prowess
Comment=Skills, MCP servers and plugins for all your AI agents
Exec="$exec_path"
Icon=prowess
Terminal=false
Categories=Development;
StartupNotify=true
StartupWMClass=prowess-desktop
EOF

if command -v desktop-file-validate >/dev/null 2>&1; then
  desktop-file-validate "$entry"
fi
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$data/applications" >/dev/null
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -f -t "$data/icons/hicolor" >/dev/null
fi
echo "Installed $entry"
