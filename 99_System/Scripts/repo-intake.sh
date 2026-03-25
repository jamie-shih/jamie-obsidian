#!/usr/bin/env bash
set -euo pipefail

DRY_RUN=false
if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=true
fi

cmd='obsidian search query="tag:repo path:\"00_Inbox/Clippings Queue\""'

if $DRY_RUN; then
  echo "[dry-run] $cmd"
  echo "[dry-run] ask: purpose, integration points, 30-minute next step"
else
  eval "$cmd"
fi
