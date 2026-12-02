# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    bootstrap.sh                                       :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: zbendahh <zbendahh@student.42.fr>          +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/11/30 10:44:11 by zbendahh          #+#    #+#              #
#    Updated: 2026/12/01 05:39:39 by zbendahh         ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

#!/bin/bash

set -euo pipefail

NAME="zbendahhs" # Node name for the K3s server
SERVER_IP="192.168.56.110" # IP address of the server node
KUBECONFIG_MODE="644" # Set the desired permissions for the kubeconfig file

if command -v k3s >/dev/null 2>&1; then
    echo "K3s is already installed. Skipping installation." 

else
    echo "Installing K3s server($NAME)..."
    curl -sfL https://get.k3s.io | \
        K3S_NODE_NAME="${NAME}" \
        INSTALL_K3S_EXEC="server --node-ip=${SERVER_IP} --write-kubeconfig-mode=${KUBECONFIG_MODE}" \
        sh -
    
    echo "K3s server($NAME) setup completed."
fi

until sudo k3s kubectl get nodes 2>/dev/null | grep -q ' Ready'; do sleep 2; done

echo "Applying Kubernetes manifests from /vagrant/confs/..."
sudo k3s kubectl apply -f /vagrant/confs/