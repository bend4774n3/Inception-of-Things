# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    bootstrap_controller.sh                            :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: zbendahh <zbendahh@student.42.fr>          +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/11/30 08:07:54 by zbendahh          #+#    #+#              #
#    Updated: 2026/12/01 05:40:54 by zbendahh         ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

#!/bin/bash

set -euo pipefail

NAME="zbendahhs" # Node name for the K3s server
SERVER_IP="192.168.56.110" # IP address of the server node
PORT="6443" # Port for the K3s server to listen on
TOKEN_PATH="/home/vagrant/shared/k3s-token" # Path to the K3s token file

if [ ! -s "$TOKEN_PATH" ]; then
  echo "K3s token not found or empty: $TOKEN_PATH"
  exit 1
fi

TOKEN="$(tr -d '\r\n' < "$TOKEN_PATH")"

if command -v k3s >/dev/null 2>&1; then
  echo "K3s is already installed. Skipping installation." 

else
  echo "Installing K3s server($NAME)..."
  curl -sfL https://get.k3s.io | \
    K3S_TOKEN="${TOKEN}" \
    K3S_NODE_NAME="${NAME}" \
    INSTALL_K3S_EXEC="server --node-ip=${SERVER_IP} --https-listen-port=${PORT}" \
    sh -

  echo "K3s server($NAME) setup completed."
fi