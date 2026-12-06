#!/usr/bin/env bash
# a3mc-debloat plugin: PreToolUse hook for the Bash tool.
#
# Acts only while the debloat-auditor sub-agent is the caller (agent_type in
# the hook input); every other Bash call passes untouched. For the auditor it
# blocks commands that change source, the lockfile, or git state. Allowed:
# cargo build/check/test/clippy/clean, read-only git, mkdir under audit/.

set -uo pipefail

input="$(cat)"

block() {
    printf 'BLOCKED by a3mc-debloat auditor guard: %s\n' "$1" >&2
    exit 2
}

# Without a JSON parser the caller cannot be identified: do not interfere.
if command -v jq >/dev/null 2>&1; then
    agent="$(printf '%s' "$input" | jq -r '.agent_type // empty' 2>/dev/null)" || exit 0
    cmd="$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)" || exit 0
elif command -v python3 >/dev/null 2>&1; then
    agent="$(printf '%s' "$input" | python3 -I -c 'import json,sys; print(json.load(sys.stdin).get("agent_type") or "")' 2>/dev/null)" || exit 0
    cmd="$(printf '%s' "$input" | python3 -I -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("command",""))' 2>/dev/null)" || exit 0
else
    exit 0
fi

case "$agent" in
    *debloat-auditor*) ;;
    *) exit 0 ;;
esac

[ -z "$cmd" ] && exit 0

stripped="$(printf '%s' "$cmd" | sed -E "s/'[^']*'//g; s/\"[^\"]*\"//g")"
pre='(^|[[:space:];|&(`\\/])'

# git state changes (any options between `git` and the subcommand)
if printf '%s' "$stripped" | grep -Eq "${pre}git([[:space:]]+[^[:space:];|&]+)*[[:space:]]+(add|commit|stash|checkout|switch|restore|reset|rebase|merge|cherry-pick|revert|clean|rm|mv|tag|am|apply|push|pull|fetch)(\b|$)"; then
    block 'the debloat auditor is read-only: git state changes are not allowed'
fi
if printf '%s' "$stripped" | grep -Eq "${pre}git([[:space:]]+[^[:space:];|&]+)*[[:space:]]+branch[[:space:]]+-[dDmM](\b|$)"; then
    block 'the debloat auditor is read-only: git branch deletion or rename is not allowed'
fi

# cargo commands that modify the tree or the lockfile
if printf '%s' "$stripped" | grep -Eq "${pre}cargo[[:space:]]+(\+[^[:space:]]+[[:space:]]+)?(fmt|fix|add|remove|rm|update|publish|install|uninstall|init|new|generate-lockfile|vendor)(\b|$)"; then
    block 'the debloat auditor is read-only: cargo commands that modify source, Cargo.toml, or Cargo.lock are not allowed'
fi
if printf '%s' "$stripped" | grep -Eq "${pre}cargo[[:space:]]+(\+[^[:space:]]+[[:space:]]+)?clippy([[:space:]]+[^|&;]*)?[[:space:]]--fix(\b|$)"; then
    block 'cargo clippy --fix is disabled'
fi

# In-place editors
if printf '%s' "$stripped" | grep -Eq "${pre}(sed|perl)[[:space:]]+[^|&;]*-[a-zA-Z]*i(\b|\.)"; then
    block 'the debloat auditor is read-only: in-place edits are not allowed'
fi

# Redirects into project files (anything except audit/)
if printf '%s' "$stripped" | grep -Eq '>>?[[:space:]]*[^[:space:]&|;]*\.(rs|toml|lock|md|json|yml|yaml|sh)(\b|$)' \
   && ! printf '%s' "$stripped" | grep -Eq '>>?[[:space:]]*(\./)?audit/'; then
    block 'the debloat auditor is read-only: redirecting output into project files is not allowed'
fi

# File mutation commands, except mkdir under audit/
if printf '%s' "$stripped" | grep -Eq "${pre}(rm|mv|cp|truncate|tee|chmod|chown|ln|touch|mkdir)([[:space:]]|$)"; then
    if printf '%s' "$stripped" | grep -Eq "${pre}mkdir[[:space:]]+(-p[[:space:]]+)?(\./)?audit/" \
       && ! printf '%s' "$stripped" | grep -Eq "${pre}(rm|mv|cp|truncate|tee|chmod|chown|ln|touch)([[:space:]]|$)"; then
        exit 0
    fi
    block 'the debloat auditor is read-only: file mutation commands are limited to mkdir under audit/'
fi

exit 0
