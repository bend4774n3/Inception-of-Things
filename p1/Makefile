# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    Makefile                                           :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: zbendahh <zbendahh@student.42.fr>          +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/11/30 08:08:36 by zbendahh          #+#    #+#              #
#    Updated: 2026/12/01 06:18:03 by zbendahh         ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

.DEFAULT_GOAL := help

MAKEFLAGS += --no-print-directory

SERVER_NODE := zbendahhs
AGENT_NODE := zbendahhsw

.PHONY: help gtoken up down reload provision status \
        ssh nodes clean fclean re

gtoken:
	@bash scripts/generate_token.sh

up: gtoken
	@vagrant up

down:
	@vagrant halt

reload:
	@vagrant reload

provision:
	@vagrant provision

status:
	@vagrant status

server:
	@vagrant ssh $(SERVER_NODE)

agent:
	@vagrant ssh $(AGENT_NODE)

nodes:
	@vagrant ssh $(SERVER_NODE) -c 'sudo k3s kubectl get nodes -o wide'

clean:
	@vagrant destroy -f

fclean: clean
	@rm -rf .vagrant
	@rm -f shared/k3s-token

re:
	@$(MAKE) fclean
	@$(MAKE) up

help:
	@echo ""
	@echo "  make gtoken      Generate K3s authentication token"
	@echo "  make up          Start virtual machines"
	@echo "  make down        Stop virtual machines"
	@echo "  make reload      Reload virtual machines"
	@echo "  make provision   Provision virtual machines"
	@echo "  make status      Show virtual machine status"
	@echo "  make server      Connect to K3s server"
	@echo "  make agent       Connect to K3s agent"
	@echo "  make nodes       List Kubernetes cluster nodes"
	@echo "  make clean       Destroy virtual machines"
	@echo "  make fclean      Remove VMs and generated files"
	@echo "  make re          Rebuild the cluster"
	@echo ""