#!/usr/bin/env bash
set -euo pipefail

word="$(wl-paste --primary --no-newline | tr -d '\r')"

if [[ -z "$word" ]]; then
  printf '%s\n' "No primary selection found" | walker -d -p "Dictionary"
  exit 0
fi

walker --provider dictionary --query "$word"
