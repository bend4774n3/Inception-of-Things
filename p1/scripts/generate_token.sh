# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    generate_token.sh                                  :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: zbendahh <zbendahh@student.42.fr>          +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/11/30 08:08:23 by zbendahh          #+#    #+#              #
#    Updated: 2026/12/01 05:42:04 by zbendahh         ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)" # Directory of the current script
PART_1_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)" # Parent directory of the script (p1)
TOKEN_PATH="$PART_1_DIR/shared/k3s-token" # Path to the K3s token file

if [ -s "$TOKEN_PATH" ]; then
    echo "K3s token already exists. Skipping generation."
    exit 0

else
    echo "Generating K3s token..."
    openssl rand -hex 32 > "$TOKEN_PATH"
    chmod 600 "$TOKEN_PATH"

    echo "K3s token generated successfully."
fi