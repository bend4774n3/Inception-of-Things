# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    Makefile                                           :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: zbendahh <zbendahh@student.42.fr>          +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/12/01 09:20:25 by zbendahh          #+#    #+#              #
#    Updated: 2026/12/03 05:53:10 by zbendahh         ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

.DEFAULT_GOAL := help

SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
MAKEFLAGS += --no-print-directory

CLUSTER   ?= iot
CONTEXT   := k3d-$(CLUSTER)
APP_NAME  ?= playground
APP_URL   ?= http://localhost:8888
KUBECTL   := kubectl --context=$(CONTEXT)

.PHONY: help install up start down status validate nodes pods namespace all \
	    ingress apply app sync password ui logs clean fclean re

install:
	@bash ./scripts/install.sh

up:
	@CLUSTER="$(CLUSTER)" bash ./scripts/setup.sh

start:
	@k3d cluster start "$(CLUSTER)"

down:
	@k3d cluster stop "$(CLUSTER)"

status:
	@k3d cluster list
	@$(KUBECTL) get nodes -o wide

nodes:
	@$(KUBECTL) get nodes -o wide

pods:
	@$(KUBECTL) get pods --all-namespaces

namespace:
	@$(KUBECTL) get namespaces argocd dev

all:
	@$(KUBECTL) get all -n dev

ingress:
	@$(KUBECTL) get ingress -n dev -o wide

logs:
	@$(KUBECTL) logs -n dev -l app=$(APP_NAME) --tail=50

apply:
	@$(KUBECTL) apply -f confs/argocd/application.yaml

validate:
	@bash -n scripts/install.sh
	@bash -n scripts/setup.sh
	@test -s confs/argocd/application.yaml
	@test -s confs/dev/deployment.yaml
	@test -s confs/dev/service.yaml
	@test -s confs/dev/ingress.yaml
	@! grep -Eq '^[[:space:]]*path:[[:space:]]*/' confs/argocd/application.yaml
	@grep -Fq 'path: p3/confs/dev' confs/argocd/application.yaml
	@if command -v python3 >/dev/null 2>&1 && \
	    python3 -c 'import yaml' >/dev/null 2>&1; then \
		python3 -c 'from pathlib import Path; import yaml; files = sorted(Path("confs").rglob("*.yaml")); \
		[yaml.safe_load(path.read_text()) for path in files]; print(f"Validated {len(files)} YAML files.")'; \
	else \
		echo "Warning: PyYAML is unavailable; YAML syntax validation was skipped."; \
	fi

sync:
	@$(KUBECTL) -n argocd annotate application $(APP_NAME) \
	    argocd.argoproj.io/refresh=hard --overwrite
	@$(KUBECTL) -n argocd wait \
	    --for=jsonpath='{.status.sync.status}'=Synced \
	    application/$(APP_NAME) --timeout=300s
	@$(KUBECTL) get application -n argocd

app:
	@curl --fail --show-error --silent $(APP_URL)/

password:
	@$(KUBECTL) -n argocd get secret argocd-initial-admin-secret \
	    -o jsonpath='{.data.password}' | base64 -d; echo

ui:
	@$(KUBECTL) port-forward --address 127.0.0.1 -n argocd svc/argocd-server 8080:443

clean:
	@if [[ "$(CLUSTER)" != "iot" ]]; then \
		echo "Error: cleanup is restricted to the iot cluster." >&2; exit 1; \
	fi
	@command -v k3d >/dev/null
	@if k3d cluster list | awk -v cluster="$(CLUSTER)" '$$1 == cluster { found=1 } END { exit !found }'; then \
		k3d cluster delete "$(CLUSTER)"; \
	else \
		echo "K3d cluster '$(CLUSTER)' does not exist."; \
	fi

fclean: clean
	@command -v kubectl >/dev/null
	@if kubectl config get-contexts -o name | grep -Fxq "$(CONTEXT)"; then \
		kubectl config delete-context "$(CONTEXT)"; \
	else \
		echo "Kubernetes context '$(CONTEXT)' does not exist."; \
	fi

re:
	@$(MAKE) fclean
	@$(MAKE) up

help:
	@echo ""
	@echo "  make install     Install Docker, kubectl and k3d"
	@echo "  make up          Create cluster and deploy Argo CD"
	@echo "  make start       Start the stopped k3d cluster"
	@echo "  make down        Stop the k3d cluster"
	@echo "  make status      Show cluster and node status"
	@echo "  make nodes       List Kubernetes nodes"
	@echo "  make pods        List all pods"
	@echo "  make namespace   List namespaces (argocd, dev)"
	@echo "  make all         List resources in the dev namespace"
	@echo "  make ingress     List ingress in the dev namespace"
	@echo "  make logs        Show app logs"
	@echo "  make apply       Apply the Argo CD Application"
	@echo "  make sync        Refresh Argo CD and wait for synchronization"
	@echo "  make password    Print Argo CD admin password"
	@echo "  make ui          Port-forward Argo CD UI on :8080"
	@echo "  make app         Query the app and report HTTP errors"
	@echo "  make validate    Validate scripts and YAML"
	@echo "  make clean       Delete the k3d cluster"
	@echo "  make fclean      Full cleanup"
	@echo "  make re          Rebuild cluster"
	@echo ""
