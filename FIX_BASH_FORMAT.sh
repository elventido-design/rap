#!/usr/bin/env bash
set -e
find . -type f -name "*.sh" -print0 | while IFS= read -r -d "" f; do
  sed -i 's/\r$//' "$f"
  chmod +x "$f"
done
echo "Scripts Bash normalizados a LF."
