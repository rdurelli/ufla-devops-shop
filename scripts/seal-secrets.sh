#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONTROLLER_NAME="sealed-secrets-controller"
CONTROLLER_NAMESPACE="kube-system"

command -v kubeseal >/dev/null || { echo "kubeseal não instalado" >&2; exit 1; }
command -v openssl >/dev/null || { echo "openssl não instalado" >&2; exit 1; }

seal_for() {
  local environment="$1"
  local namespace="ufla-shop-${environment}"
  local values_file="$ROOT/charts/ufla-shop/values-${environment}.yaml"
  local token sealed_json ciphertext

  token="$(openssl rand -hex 32)"
  sealed_json="$(kubectl create secret generic ufla-shop-secrets \
    --namespace "$namespace" \
    --from-literal="DEMO_TOKEN=$token" \
    --dry-run=client -o json |
    kubeseal --scope strict \
      --controller-name "$CONTROLLER_NAME" \
      --controller-namespace "$CONTROLLER_NAMESPACE" \
      --format json)"
  unset token

  ciphertext="$(printf '%s' "$sealed_json" | python3 -c 'import json,sys; print(json.load(sys.stdin)["spec"]["encryptedData"]["DEMO_TOKEN"])')"
  python3 - "$values_file" "$ciphertext" <<'PY'
import json
import pathlib
import re
import sys

path = pathlib.Path(sys.argv[1])
ciphertext = sys.argv[2]
text = path.read_text()
pattern = re.compile(r"(?m)^(\s*encryptedDemoToken:\s*).*$")
updated, count = pattern.subn(lambda match: match.group(1) + json.dumps(ciphertext), text, count=1)
if count != 1:
    raise SystemExit(f"Não encontrei encryptedDemoToken em {path}")
path.write_text(updated)
PY
  echo "Ciphertext criado para $namespace e gravado em ${values_file#$ROOT/}. Nenhum Secret em texto claro foi salvo."
}

seal_for staging
seal_for prod
