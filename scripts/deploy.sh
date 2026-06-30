#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../terraform"

echo "[deploy] Initializing Terraform..."
terraform init

echo "[deploy] Applying Falco..."
terraform apply -auto-approve

echo "[deploy] Waiting for Falco pods..."
kubectl wait --for=condition=Ready pods -l app.kubernetes.io/name=falco -n falco-system --timeout=180s

echo ""
echo "Falco deployed. View alerts:"
echo "  kubectl logs -l app.kubernetes.io/name=falco -n falco-system -f"
echo ""
echo "Run test: ./scripts/test.sh"
