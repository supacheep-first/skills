#!/bin/bash
# PreToolUse guard of the goldfish agent. bypassPermissions ignores `permissionMode: plan` and
# `Bash(cmd:*)` tool patterns, so this hook is what keeps it read-only.
# Catches accidents, not adversaries: quoted text is stripped so `grep "=>"` passes.
cmd=$(jq -r '.tool_input.command // ""')
bare=$(printf '%s' "$cmd" | sed -E "s/'[^']*'//g; s/\"[^\"]*\"//g; s/[0-9]*>&[0-9]+//g; s#[0-9]*>[[:space:]]*/dev/null##g")
start='(^|[;&|(]|\n)[[:space:]]*'
end='([[:space:]]|$)'
if printf '%s' "$bare" | grep -Eq ">|${start}(rm|mv|cp|touch|mkdir|tee|chmod|ln|dd|npm|pnpm|npx|node|python3?)${end}|git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+(add|commit|push|checkout|switch|stash|reset|clean|merge|rebase|restore|worktree)${end}|sed[[:space:]]+-i|find.*-delete"; then
  echo "goldfish reads only: this command writes or runs code. Read files with Read, find, grep, sed -n, git show, git log, git grep." >&2
  exit 2
fi
