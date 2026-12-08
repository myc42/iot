#!/bin/bash
set -e
IP=192.168.56.110
IFACE=$(ip -o -4 addr show | awk -v ip="$IP" '$4 ~ "^"ip"/" {print $2}')

# Le demarrage peut depasser le delai de systemd (VM imbriquee) : on attend nous-memes
curl -sfL https://get.k3s.io | sh -s - server \
  --node-ip "$IP" \
  --advertise-address "$IP" \
  --flannel-iface "$IFACE" \
  --write-kubeconfig-mode 644 || echo "K3s lent a demarrer, on attend..."

until kubectl get nodes >/dev/null 2>&1; do sleep 3; done
until [ -f /var/lib/rancher/k3s/server/node-token ]; do sleep 1; done
cp /var/lib/rancher/k3s/server/node-token /vagrant/confs/token
echo "Server pret."
