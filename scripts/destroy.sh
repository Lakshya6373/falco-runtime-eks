#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../terraform"

echo "[destroy] Cleaning up test pods..."
kubectl delete pod falco-event-generator --ignore-not-found

echo "[destroy] Destroying Terraform resources..."
terraform destroy -auto-approve

echo "[destroy] Falco removed."
