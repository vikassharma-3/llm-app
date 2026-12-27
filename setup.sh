#!/usr/bin/env bash
# Builds the lab on a fresh cluster. Safe to run more than once.
# New files in app/ are picked up automatically.
set -euo pipefail
cd "$(dirname "$0")"
NS=llm-app

echo "== Platform: storage and metrics"
kubectl apply -k platform
kubectl -n local-path-storage rollout status deploy/local-path-provisioner --timeout=180s

echo "== App"
kubectl apply -f app/10-config.yaml
# random password, created once and never written to a file
kubectl -n $NS get secret postgres-secret >/dev/null 2>&1 || \
  kubectl -n $NS create secret generic postgres-secret --from-literal=password="$(openssl rand -hex 16)"
kubectl apply -f app/

echo "== Waiting for everything to be ready"
for w in $(kubectl -n $NS get sts,deploy -o name); do
  kubectl -n $NS rollout status "$w" --timeout=600s
done
kubectl config set-context --current --namespace=$NS
kubectl -n $NS get pod,pvc,svc -o wide
echo "== Done"
