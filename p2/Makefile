# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    Makefile                                           :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: zbendahh <zbendahh@student.42.fr>          +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/11/30 10:44:16 by zbendahh          #+#    #+#              #
#    Updated: 2026/12/01 06:12:57 by zbendahh         ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

.DEFAULT_GOAL := help

MAKEFLAGS += --no-print-directory

SERVER_NODE := zbendahhs
SERVER_IP   := 192.168.56.110

.PHONY: help up down reload provision status server \
        nodes pods all ingress apps clean fclean re

up:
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

nodes:
	@vagrant ssh $(SERVER_NODE) -c "sudo k3s kubectl get nodes -o wide"

pods:
	@vagrant ssh $(SERVER_NODE) -c "sudo k3s kubectl get pods -A"

all:
	@vagrant ssh $(SERVER_NODE) -c "sudo k3s kubectl get all -A"

ingress:
	@vagrant ssh $(SERVER_NODE) -c "sudo k3s kubectl get ingress -A -o wide"

apps:
	@echo "Host app1.com"
	@curl -s -H "Host: app1.com" http://$(SERVER_IP) | grep -E 'id="message"|<td>app' -A1 | head -n 6
	@echo "Host app2.com"
	@curl -s -H "Host: app2.com" http://$(SERVER_IP) | grep -E 'id="message"|<td>app' -A1 | head -n 6
	@echo "Default (app3)"
	@curl -s http://$(SERVER_IP) | grep -E 'id="message"|<td>app' -A1 | head -n 6

clean:
	@vagrant destroy -f

fclean: clean
	@rm -rf .vagrant

re:
	@$(MAKE) fclean
	@$(MAKE) up

help:
	@echo ""
	@echo "make up          Start virtual machines"
	@echo "make down        Stop virtual machines"
	@echo "make reload      Reload virtual machines"
	@echo "make provision   Provision virtual machines"
	@echo "make status      Show virtual machine status"
	@echo "make server      Connect to K3s server"
	@echo "make nodes       List Kubernetes cluster nodes"
	@echo "make pods        List all pods"
	@echo "make all         List all Kubernetes resources"
	@echo "make ingress     List ingress resources"
	@echo "make apps        Test app1.com, app2.com and default app"
	@echo "make clean       Destroy virtual machines"
	@echo "make fclean      Remove Vagrant state"
	@echo "make re          Rebuild the cluster"
	@echo ""
