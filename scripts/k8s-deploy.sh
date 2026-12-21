#!/usr/bin/env bash
set -euo pipefail

# Deploy the 3-tier Ad Spend Optimization stack to Kubernetes using Docker Hub images.
# Usage:
#   DOCKERHUB_USERNAME=<your-user> bash scripts/k8s-deploy.sh
# Optional env vars:
#   POSTGRES_PASSWORD, SECRET_KEY, DEMO_PASSWORD, SEED_DEMO=true

DOCKERHUB_USERNAME="${DOCKERHUB_USERNAME:?Set DOCKERHUB_USERNAME to your Docker Hub username}"
POSTGRES_PASSWORD="${POSTGRES_PASSWORD:-adopt-k8s-pg-change-me}"
SECRET_KEY="${SECRET_KEY:-k8s-demo-secret-key-please-change-to-at-least-32-chars}"
DEMO_PASSWORD="${DEMO_PASSWORD:-DemoPassword123!}"
SEED_DEMO="${SEED_DEMO:-false}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
K8S_DIR="${SCRIPT_DIR}/../k8s"

MANIFESTS=(
  "01-configmap.yaml"
  "03-storage.yaml"
  "04-postgres.yaml"
  "05-redis.yaml"
  "06-backend.yaml"
  "07-frontend.yaml"
)

echo "==> Applying namespace..."
kubectl apply -f "${K8S_DIR}/00-namespace.yaml"

echo "==> Creating/updating app-secret..."
DATABASE_URL="postgresql+psycopg://adoptimizer:${POSTGRES_PASSWORD}@db:5432/adoptimizer"
kubectl -n ad-optimizer create secret generic app-secret \
  --from-literal="POSTGRES_PASSWORD=${POSTGRES_PASSWORD}" \
  --from-literal="DATABASE_URL=${DATABASE_URL}" \
  --from-literal="SECRET_KEY=${SECRET_KEY}" \
  --from-literal="DEMO_PASSWORD=${DEMO_PASSWORD}" \
  --dry-run=client -o yaml | kubectl apply -f -

echo "==> Applying Kubernetes manifests for Docker Hub user '${DOCKERHUB_USERNAME}'..."
for file in "${MANIFESTS[@]}"; do
  sed "s|DOCKERHUB_USERNAME|${DOCKERHUB_USERNAME}|g" "${K8S_DIR}/${file}" | kubectl apply -f -
done

echo "==> Waiting for rollouts..."
for deploy in db redis backend frontend; do
  kubectl -n ad-optimizer rollout status "deployment/${deploy}" --timeout=300s
done

if [[ "${SEED_DEMO}" == "true" ]]; then
  echo "==> Running optional seed-demo job..."
  kubectl -n ad-optimizer delete job seed-demo --ignore-not-found
  sed "s|DOCKERHUB_USERNAME|${DOCKERHUB_USERNAME}|g" "${K8S_DIR}/optional/seed-job.yaml" | kubectl apply -f -
  kubectl -n ad-optimizer wait --for=condition=complete job/seed-demo --timeout=180s
fi

echo ""
echo "==> Cluster status:"
kubectl -n ad-optimizer get pods -o wide
kubectl -n ad-optimizer get svc
kubectl -n ad-optimizer get pvc
echo ""
echo "==> App URL: http://localhost:30080 (health: http://localhost:30080/api/health)"
