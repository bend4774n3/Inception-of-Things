# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    bootstrap_agent.sh                                 :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: zbendahh <zbendahh@student.42.fr>          +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/11/30 08:08:18 by zbendahh          #+#    #+#              #
#    Updated: 2026/12/01 06:11:13 by zbendahh         ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

#!/bin/bash

set -euo pipefail

NAME="zbendahhsw" # Node name for the K3s agent
SERVER_IP="192.168.56.110" # IP address of the server node
WORKER_IP="192.168.56.111" # IP address of the agent node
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
  echo "Installing K3s agent($NAME)..."
  curl -sfL https://get.k3s.io | \
    K3S_URL="https://${SERVER_IP}:${PORT}" \
    K3S_TOKEN="${TOKEN}" \
    K3S_NODE_NAME="${NAME}" \
    INSTALL_K3S_EXEC="agent --node-ip=${WORKER_IP}" \
    sh -
      
  echo "K3s agent($NAME) setup completed."
fi