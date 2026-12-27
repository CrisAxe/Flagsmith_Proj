#!/usr/bin/env bash
# Restarts the Pods that started before Calico was ready.
# Usage: fix-pod-network.sh <kubectl-context>
set -euo pipefail

context="$1"
k() { kubectl --context "$context" "$@"; }

k -n kube-system rollout status daemonset/calico-node --timeout=300s

k -n kube-system rollout restart deployment/coredns deployment/calico-kube-controllers
k -n local-path-storage rollout restart deployment/local-path-provisioner

k -n kube-system rollout status deployment/coredns --timeout=300s
k -n kube-system rollout status deployment/calico-kube-controllers --timeout=300s
k -n local-path-storage rollout status deployment/local-path-provisioner --timeout=300s