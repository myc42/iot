#!/bin/bash
set -e
IP=192.168.56.110
IFACE=$(ip -o -4 addr show | awk -v ip="$IP" '$4 ~ "^"ip"/" {print $2}')

# K3S_TOKEN est fourni par le Vagrantfile
curl -sfL https://get.k3s.io | sh -s - server \
  --node-ip "$IP" \
  --advertise-address "$IP" \
  --flannel-iface "$IFACE" \
  --write-kubeconfig-mode 644 || echo "K3s lent a demarrer, on attend..."

until kubectl get nodes >/dev/null 2>&1; do sleep 3; done
echo "Server pret."
