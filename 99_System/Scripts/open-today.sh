#!/usr/bin/env bash
set -euo pipefail

DRY_RUN=false
if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=true
fi

today=$(date +%F)
cmd="obsidian daily open --date \"$today\""

if $DRY_RUN; then
  echo "[dry-run] $cmd"
else
  eval "$cmd"
fi
