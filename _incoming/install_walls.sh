#!/bin/bash
set -euo pipefail
ROOT="${1:-$HOME/Desktop/Outrage_Odyssey_Project}"
TGZ="$ROOT/_incoming/ep1-wall-slices.tgz"
EXTRACT="$ROOT/_incoming/ep1-wall-extract"
mkdir -p "$ROOT/_incoming" "$EXTRACT"
if [[ ! -f "$TGZ" ]]; then
  echo "MISSING $TGZ" >&2
  exit 1
fi
rm -rf "$EXTRACT"
mkdir -p "$EXTRACT"
tar -xzf "$TGZ" -C "$EXTRACT"
DEST="$ROOT/godot/assets/tiles/diner"
# Map pack names → catalog filenames
cp -f "$EXTRACT/diner/wall_se.png" "$DEST/wall_se.png"
cp -f "$EXTRACT/diner/wall_sw.png" "$DEST/wall_sw.png"
cp -f "$EXTRACT/diner/wall_corner_inner.png" "$DEST/wall_corner_in.png"
cp -f "$EXTRACT/diner/wall_corner_outer.png" "$DEST/wall_corner_out.png"
cp -f "$EXTRACT/diner/wall_door_se.png" "$DEST/door_se.png"
cp -f "$EXTRACT/diner/wall_window_se.png" "$DEST/window_se.png"
# Keep alternate names available for probes
cp -f "$EXTRACT/diner/wall_corner.png" "$DEST/wall_corner.png"
cp -f "$EXTRACT/diner/wall_door.png" "$DEST/wall_door.png"
cp -f "$EXTRACT/diner/wall_window.png" "$DEST/wall_window.png"
cp -f "$EXTRACT/ArtSource/EP1_WALL_SLICES_NOTE.md" "$ROOT/ArtSource/EP1_WALL_SLICES_NOTE.md"
echo "Installed wall slices into $DEST"
ls -la "$DEST"/wall_se.png "$DEST"/wall_sw.png "$DEST"/wall_corner_in.png "$DEST"/wall_corner_out.png "$DEST"/door_se.png "$DEST"/window_se.png
