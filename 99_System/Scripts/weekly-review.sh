#!/usr/bin/env bash
set -euo pipefail

DRY_RUN=false
if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=true
fi

append='## Weekly Review\n- Wins:\n- Blockers:\n- Next Week:'
cmd="obsidian daily:append content=\"$append\""

if $DRY_RUN; then
  echo "[dry-run] $cmd"
else
  eval "$cmd"
fi
