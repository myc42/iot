#!/bin/bash
set -e
IP=192.168.56.110
IFACE=$(ip -o -4 addr show | awk -v ip="$IP" '$4 ~ "^"ip"/" {print $2}')

# 1. K3s server
curl -sfL https://get.k3s.io | sh -s - server \
  --node-ip "$IP" \
  --flannel-iface "$IFACE" \
  --write-kubeconfig-mode 644 || echo "K3s lent a demarrer, on attend..."

# 2. Manifests : K3s applique automatiquement ce dossier
until kubectl get nodes >/dev/null 2>&1; do sleep 3; done
mkdir -p /var/lib/rancher/k3s/server/manifests
cp /vagrant/confs/*.yaml /var/lib/rancher/k3s/server/manifests/

# 3. Attendre Traefik et les apps
echo "En attente de Traefik et des applications..."
for d in "kube-system/traefik" "default/app1" "default/app2" "default/app3"; do
  ns=${d%/*}; name=${d#*/}
  until kubectl get deployment "$name" -n "$ns" >/dev/null 2>&1; do sleep 2; done
  kubectl rollout status deployment/"$name" -n "$ns" --timeout=180s
done
echo "P2 prete."
