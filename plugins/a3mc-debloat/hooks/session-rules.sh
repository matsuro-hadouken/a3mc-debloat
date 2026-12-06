#!/usr/bin/env bash
# a3mc-debloat plugin: SessionStart hook (startup, resume, clear, compact).
#
# Prints the bloat prevention rules so they are in context from the first
# turn and again after every compaction. Silent outside Rust projects.

set -uo pipefail

root="${CLAUDE_PROJECT_DIR:-$PWD}"
[ -f "$root/Cargo.toml" ] || exit 0

plugin_root="$(cd "$(dirname "$0")/.." && pwd)" || exit 0
rules="$plugin_root/rules/rules.md"
[ -f "$rules" ] || exit 0

cat "$rules"
exit 0
