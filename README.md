# Falco Runtime Security on EKS

Runtime threat detection for Kubernetes using Falco. Detects suspicious container behavior (shell spawning, sensitive file access, privilege escalation) in real-time on EKS.

## What This Sets Up

- Falco DaemonSet on all EKS worker nodes via Helm
- Default + custom security rules
- Falcosidekick for alert routing (stdout + webhook)
- Integration with Prometheus for metrics
- Event generator for testing detections

## Architecture

```
Worker Node                         Alert Pipeline
+-------------------+               +------------------+
| Falco DaemonSet   |  alerts --->  | Falcosidekick    |
| (kernel syscalls) |               | - stdout logging |
+-------------------+               | - Prometheus     |
                                    +------------------+
```

Falco uses eBPF to tap into kernel syscalls without modifying the kernel. It evaluates events against rules and fires alerts when suspicious behavior is detected.

## Prerequisites

- EKS cluster running (from terraform-aws-foundation)
- kubectl configured for the cluster
- Terraform >= 1.7.0
- Helm CLI (for local inspection only)

## Project Structure

```
falco-runtime-eks/
  terraform/         - Falco Helm deployment via Terraform
  rules/             - Custom Falco detection rules
  manifests/         - ServiceMonitor + test workloads
  scripts/           - deploy.sh, test.sh, destroy.sh
```

## Deployment

```bash
chmod +x scripts/*.sh
./scripts/deploy.sh
```

## Testing Detections

```bash
# Run the event generator (triggers all default rules)
./scripts/test.sh

# Manual tests
kubectl exec -it <pod> -- bash            # Terminal shell in container
kubectl exec -it <pod> -- cat /etc/shadow # Read sensitive file
```

## Viewing Alerts

```bash
# Falco logs
kubectl logs -l app.kubernetes.io/name=falco -n falco-system -f

# Falcosidekick logs (formatted output)
kubectl logs -l app.kubernetes.io/name=falcosidekick -n falco-system -f

# If Prometheus is deployed
kubectl port-forward svc/prometheus-kube-prometheus-prometheus 9090:9090 -n monitoring
# Query: falco_events{priority="Critical"}
```

## Custom Rules

Custom rules in `rules/custom-rules.yaml` detect:
- Reverse shells from containers
- Cryptocurrency mining processes
- Sensitive mount paths (Docker socket, kubelet)
- Write to /etc/ directories

## Key Falco Concepts

| Concept | Description |
|---------|-------------|
| Rule | Condition + output defining a detection |
| Macro | Reusable condition snippet |
| List | Named collection of items for matching |
| Priority | EMERGENCY, ALERT, CRITICAL, ERROR, WARNING, NOTICE, INFO, DEBUG |
| Source | syscall (kernel) or k8s_audit (API server) |

## Cleanup

```bash
./scripts/destroy.sh
```
