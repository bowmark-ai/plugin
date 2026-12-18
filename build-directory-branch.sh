#!/usr/bin/env bash
# Builds a Claude-directory-only tree for the public mirror's `directory` branch.
# Unverified org portal scans fail when they see Codex/Cursor/.mcp.json at repo root.
# This branch flattens `.claude-plugin/*` to the repo root so scans see only Claude
# manifests plus repo-root `skills/`, which is what the portal validator expects.
set -euo pipefail

src="${1:?usage: build-directory-branch.sh <packages/plugin source> <output dir>}"
out="${2:?usage: build-directory-branch.sh <source> <output>}"

rm -rf "$out"
mkdir -p "$out"

cp "$src/.claude-plugin/plugin.json" "$out/plugin.json"
# No marketplace.json on directory: portal source is repository root for a plugin
# bundle; a root marketplace.json makes the scanner treat the repo as a marketplace and
# report "No plugin.json" (verified 73dd52f fc3e8c75 2026-12-17).
cp "$src/.claude-plugin/icon.png" "$out/icon.png"
cp -R "$src/skills" "$out/skills"
cp "$src/LICENSE" "$src/README.md" "$src/SECURITY.md" "$out/"
# No .claude-plugin/ subtree: submission path is repository root; a nested copy makes the
# portal report "Plugin couldn't be read completely" and flags skills "not where Claude reads
# them" (ff0f09c / 3d5d33e fc3e8c75 2026-12-17). No assets/: duplicate icons confused scans.

echo "directory branch tree:"
find "$out" -mindepth 1 -type f | sort