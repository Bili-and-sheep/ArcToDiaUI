#!/bin/bash
# Deploy local tweaks to DiaPatches
set -euo pipefail

LOCAL_DIR="$HOME/Library/Application Support/DiaPatches/local"
TWEAKS_DIR="$(dirname "$0")/tweaks"

mkdir -p "$LOCAL_DIR"

for f in "$TWEAKS_DIR"/*.m; do
    [ -f "$f" ] || continue
    cp "$f" "$LOCAL_DIR/"
    echo "deployed $(basename "$f")"
done

echo "restart Dia to load new tweaks"
