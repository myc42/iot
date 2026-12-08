#!/bin/bash
set -e
IP=192.168.56.111
IFACE=$(ip -o -4 addr show | awk -v ip="$IP" '$4 ~ "^"ip"/" {print $2}')

# Attendre que l'API du server reponde
until curl -sk https://192.168.56.110:6443 >/dev/null; do sleep 3; done

curl -sfL https://get.k3s.io | K3S_URL=https://192.168.56.110:6443 sh -s - agent \
  --node-ip "$IP" \
  --flannel-iface "$IFACE" || echo "Agent lent a demarrer, on attend..."

until systemctl is-active --quiet k3s-agent; do sleep 3; done
echo "Worker pret."
