#!/usr/bin/env bash
set -euo pipefail

DRY_RUN=false
if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=true
fi

cmd='obsidian search query="path:\"00_Inbox/Clippings Queue\""'

if $DRY_RUN; then
  echo "[dry-run] $cmd"
  echo "[dry-run] route outputs using 99_System/Prompts/parse-clippings.md"
else
  eval "$cmd"
fi
