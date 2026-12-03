#!/usr/bin/env bash
# Fail if this machine's home path is baked into a tracked file.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

if git grep -n -e '/home/red' -- . ':(exclude)check-portability.sh'; then
    echo "Hardcoded /home/red path found. Use \$HOME or ~ instead." >&2
    exit 1
fi

echo "No hardcoded /home/red paths."
