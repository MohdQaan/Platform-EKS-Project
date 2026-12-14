#!/usr/bin/env bash
set -euo pipefail

ENV="${ENV:-dev}"
case "$ENV" in dev|stage|prod) ;; *) echo "ENV must be dev, stage or prod"; exit 1 ;; esac
CLUSTER_NAME="${CLUSTER_NAME:-${ENV}-eks}"
REGION="${REGION:-us-east-1}"
REPO_URL="${REPO_URL:-git@github.com:MohdQaan/k8s-apps.git}"
KEY_FILE="${KEY_FILE:-$HOME/.ssh/argocd-k8s-apps}"
ARGOCD_VERSION="${ARGOCD_VERSION:-v3.6.4}"
APP_FILE="argocd/applications/demo.yaml"

[ -f "$KEY_FILE" ] || { echo "Deploy key not found: $KEY_FILE"; exit 1; }
[ -f "$APP_FILE" ] || { echo "Run this from the repo root"; exit 1; }

echo "==> Connecting kubectl to $CLUSTER_NAME"
aws eks update-kubeconfig --region "$REGION" --name "$CLUSTER_NAME"
kubectl get nodes

echo "==> Installing ArgoCD $ARGOCD_VERSION"
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n argocd --server-side --force-conflicts \
  -f "https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml"

echo "==> Waiting for ArgoCD to be ready"
kubectl wait --for=condition=Established crd/applications.argoproj.io --timeout=120s
kubectl -n argocd rollout status deployment/argocd-server --timeout=300s
kubectl -n argocd rollout status deployment/argocd-repo-server --timeout=300s
kubectl -n argocd rollout status statefulset/argocd-application-controller --timeout=300s

echo "==> Giving ArgoCD read access to the app repo"
kubectl -n argocd create secret generic repo-k8s-apps \
  --from-literal=type=git \
  --from-literal=url="$REPO_URL" \
  --from-file=sshPrivateKey="$KEY_FILE" \
  --dry-run=client -o yaml | kubectl apply -f -
kubectl -n argocd label secret repo-k8s-apps argocd.argoproj.io/secret-type=repository --overwrite

echo "==> Creating the demo Application"
kubectl apply -f argocd/applications/
kubectl apply -f "argocd/envs/${ENV}/"

echo "Done. Open the UI with: kubectl port-forward svc/argocd-server -n argocd 8888:443"
echo "Admin password: kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo"