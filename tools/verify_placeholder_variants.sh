#!/usr/bin/env bash
# Verify underworld/cloud placeholder art and BGM exist (step 48 acceptance).
# Run from project root: ./tools/verify_placeholder_variants.sh

set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

TILES="$ROOT/assets/art/tiles"
MUSIC="$ROOT/assets/audio/music"

missing=0
for f in ground_underground.png ground_cloud.png brick_underground.png brick_cloud.png hills_underground.png hills_cloud.png cloud_underground.png; do
	if [ ! -f "$TILES/$f" ]; then
		echo "Missing: assets/art/tiles/$f"
		missing=1
	fi
done
for f in underground.wav cloud.wav; do
	if [ ! -f "$MUSIC/$f" ]; then
		echo "Missing: assets/audio/music/$f"
		missing=1
	fi
done

if [ $missing -eq 1 ]; then
	echo "Run: python tools/generate_placeholder_art.py && python tools/generate_placeholder_sfx.py"
	exit 1
fi
echo "Placeholder variants OK (tiles + BGM)."
exit 0
