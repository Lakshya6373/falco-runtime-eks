#!/usr/bin/env bash
set -euo pipefail

echo "[test] Running Falco event generator..."
kubectl apply -f "$(dirname "${BASH_SOURCE[0]}")/../manifests/event-generator.yaml"

echo "[test] Waiting for event generator to start..."
kubectl wait --for=condition=Ready pod/falco-event-generator --timeout=60s 2>/dev/null || true
sleep 10

echo "[test] Recent Falco alerts:"
kubectl logs -l app.kubernetes.io/name=falco -n falco-system --tail=30

echo ""
echo "[test] Manual tests you can try:"
echo "  kubectl run test-shell --image=nginx:1.27-alpine --restart=Never -- sleep 3600"
echo "  kubectl exec -it test-shell -- bash                 # triggers: Terminal shell"
echo "  kubectl exec -it test-shell -- cat /etc/shadow      # triggers: Read sensitive file"
echo ""
echo "[test] Cleaning up event generator..."
kubectl delete pod falco-event-generator --ignore-not-found
