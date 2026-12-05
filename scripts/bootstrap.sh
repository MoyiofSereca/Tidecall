#!/usr/bin/env bash
# Clone the upstream reference projects into third_party/ (optional).
# TideCall does not vendor upstream code; clones are gitignored.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/third_party"
OPEN_LLM_VTUBER="${OPEN_LLM_VTUBER:-https://github.com/Open-LLM-VTuber/Open-LLM-VTuber.git}"
AITUBER_KIT="${AITUBER_KIT:-https://github.com/tegnike/aituber-kit.git}"

command -v git >/dev/null 2>&1 || {
  echo "Git is required. Install it from https://git-scm.com/downloads" >&2
  exit 1
}

mkdir -p "$ROOT"

clone_if_missing() {
  local url="$1" name="$2" dest="$ROOT/$2"
  if [ -d "$dest" ]; then
    echo "skip   $name (already present)"
    return
  fi
  echo "clone  $name"
  git clone --depth 1 "$url" "$dest"
}

clone_if_missing "$OPEN_LLM_VTUBER" "Open-LLM-VTuber"
clone_if_missing "$AITUBER_KIT" "aituber-kit"

echo
echo "Done. Upstream copies are in $ROOT and are gitignored."
