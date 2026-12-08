#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLUSTER=bonus

# 1. Cluster k3d dedie au bonus
if ! k3d cluster list | grep -q "^${CLUSTER} "; then
  k3d cluster create "$CLUSTER"
fi
kubectl config use-context "k3d-${CLUSTER}"

# 2. Namespaces
for ns in argocd dev gitlab; do
  kubectl create namespace "$ns" --dry-run=client -o yaml | kubectl apply -f -
done

# 3. GitLab (long : telechargement de l'image + premier demarrage ~10 min)
kubectl apply -f "$DIR/../confs/gitlab.yaml"

# 4. Argo CD
kubectl apply -n argocd --server-side --force-conflicts \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl wait --for=condition=available deployment --all -n argocd --timeout=300s

echo "Attente de GitLab (peut prendre 10-15 min)..."
kubectl wait --for=condition=available deployment/gitlab -n gitlab --timeout=1800s

echo
echo "GitLab pret. Mot de passe root : $(kubectl -n gitlab get secret gitlab-root -o jsonpath='{.data.password}' | base64 -d)"
echo "Argo CD admin : $(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d)"
echo
kubectl apply -f "$DIR/../confs/repo-secret.yaml"
echo "Etape suivante : creer le projet 'jmafueni-iot' (sous root) dans GitLab, y pousser manifests/, puis :"
echo "  kubectl apply -f $DIR/../confs/application.yaml"
