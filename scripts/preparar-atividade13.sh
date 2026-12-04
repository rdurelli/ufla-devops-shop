#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
README="$ROOT/README.md"
SECTION="$ROOT/README-atividade-13.md"
if ! grep -q '^## Atividade 13 — Terraform local$' "$README"; then
  printf '\n\n' >> "$README"
  cat "$SECTION" >> "$README"
fi
echo "Seção da Atividade 13 incluída no README.md."
