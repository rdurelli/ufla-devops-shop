#!/usr/bin/env bash
set -euo pipefail

context="$(kubectl config current-context)"
if [[ "$context" != "kind-atividade-09" ]]; then
  echo "Contexto atual: $context. Execute: kubectl config use-context kind-atividade-09" >&2
  exit 1
fi

kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n argocd --server-side --force-conflicts \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl wait --for=condition=Established crd/applications.argoproj.io --timeout=180s

helm repo add sealed-secrets https://bitnami.github.io/sealed-secrets --force-update
helm repo update
helm upgrade --install sealed-secrets sealed-secrets/sealed-secrets \
  -n kube-system --create-namespace \
  --set-string fullnameOverride=sealed-secrets-controller \
  --wait --timeout 180s

kubectl rollout status deployment/argocd-server -n argocd --timeout=180s
kubectl rollout status deployment/sealed-secrets-controller -n kube-system --timeout=180s

if ! command -v kubeseal >/dev/null 2>&1; then
  version="$(curl -fsSL https://api.github.com/repos/bitnami/sealed-secrets/releases/latest \
    | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"].lstrip("v"))')"
  archive="/tmp/kubeseal-${version}-linux-amd64.tar.gz"
  curl -fsSL "https://github.com/bitnami/sealed-secrets/releases/download/v${version}/kubeseal-${version}-linux-amd64.tar.gz" -o "$archive"
  tar -xzf "$archive" -C /tmp kubeseal
  sudo install -m 755 /tmp/kubeseal /usr/local/bin/kubeseal
fi

kubeseal --version
printf '\nArgoCD e Sealed Secrets prontos. Próximo passo: bash scripts/seal-secrets.sh\n'
