#!/bin/bash
set -e
IP=192.168.56.110
# Interface qui porte l'IP privee (eth1, enp0s8...)
IFACE=$(ip -o -4 addr show | awk -v ip="$IP" '$4 ~ "^"ip"/" {print $2}')

curl -sfL https://get.k3s.io | sh -s - server \
  --node-ip "$IP" \
  --advertise-address "$IP" \
  --flannel-iface "$IFACE" \
  --write-kubeconfig-mode 644

# Partager le token avec le worker via le dossier partage
until [ -f /var/lib/rancher/k3s/server/node-token ]; do sleep 1; done
cp /var/lib/rancher/k3s/server/node-token /vagrant/confs/token
