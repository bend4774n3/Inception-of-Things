#!/usr/bin/env bash
# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    setup.sh                                           :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: zbendahh <zbendahh@student.42.fr>          +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/12/01 09:19:27 by zbendahh          #+#    #+#              #
#    Updated: 2026/12/01 09:19:28 by zbendahh         ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

set -euo pipefail

CLUSTER="${CLUSTER:-iot}"
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONTEXT="k3d-${CLUSTER}"
APP_URL="${APP_URL:-http://127.0.0.1:8888}"
SCRIPT_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"

for command in docker k3d kubectl curl; do
  if ! command -v "$command" >/dev/null 2>&1; then
    echo "Error: $command is not installed. Run 'make install' first." >&2
    exit 1
  fi
done

if ! docker info >/dev/null 2>&1; then
  CURRENT_USER="$(id -un)"
  DOCKER_GROUP_MEMBERS="$(getent group docker | awk -F: '{print $4}' || true)"
  if [[ "${IOT_DOCKER_GROUP_REEXEC:-0}" != 1 &&
        ",$DOCKER_GROUP_MEMBERS," == *",$CURRENT_USER,"* ]] &&
      command -v sg >/dev/null 2>&1; then
    printf -v SCRIPT_QUOTED '%q' "$SCRIPT_PATH"
    echo "Docker group membership is inactive in this shell; retrying setup in the docker group."
    exec sg docker -c "IOT_DOCKER_GROUP_REEXEC=1 exec bash ${SCRIPT_QUOTED}"
  fi

  echo "Error: Docker daemon access failed. Ensure Docker is running and that '$CURRENT_USER' can access its socket." >&2
  exit 1
fi

if ! k3d cluster list | awk -v cluster="$CLUSTER" '$1 == cluster { found=1 } END { exit !found }'; then
  echo "Creating K3d cluster '$CLUSTER'..."
  k3d cluster create "$CLUSTER" \
    --servers 1 \
    --agents 1 \
    --port "8888:80@loadbalancer" \
    --wait
elif ! kubectl --context="$CONTEXT" --request-timeout=5s get nodes >/dev/null 2>&1; then
  echo "Starting existing K3d cluster '$CLUSTER'..."
  k3d cluster start "$CLUSTER"
fi

kubectl config use-context "$CONTEXT"
KUBECTL=(kubectl --context="$CONTEXT")

"${KUBECTL[@]}" wait --for=condition=Ready nodes --all --timeout=300s

"${KUBECTL[@]}" create namespace argocd --dry-run=client -o yaml | "${KUBECTL[@]}" apply -f -
"${KUBECTL[@]}" create namespace dev --dry-run=client -o yaml | "${KUBECTL[@]}" apply -f -

echo "Installing Argo CD..."
"${KUBECTL[@]}" apply --server-side -n argocd \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/v3.6.4/manifests/install.yaml

"${KUBECTL[@]}" wait --for=condition=Established --timeout=180s \
  crd/applications.argoproj.io

echo "Waiting for Argo CD workloads..."
"${KUBECTL[@]}" wait --for=create deployment/argocd-server \
  -n argocd --timeout=300s
ARGO_WORKLOADS="$("${KUBECTL[@]}" get deployments,statefulsets -n argocd -o name)"
if [[ -z "$ARGO_WORKLOADS" ]]; then
  echo "Error: Argo CD installation created no workloads." >&2
  exit 1
fi
while IFS= read -r workload; do
  "${KUBECTL[@]}" rollout status -n argocd "$workload" --timeout=600s
done <<< "$ARGO_WORKLOADS"
"${KUBECTL[@]}" wait --for=condition=Ready pod --all -n argocd --timeout=600s

"${KUBECTL[@]}" apply -f "$PROJECT_DIR/confs/argocd/application.yaml"

echo "Waiting for Argo CD to synchronize the application..."
"${KUBECTL[@]}" wait -n argocd \
  --for=jsonpath='{.status.sync.status}'=Synced \
  application/playground --timeout=600s
"${KUBECTL[@]}" wait -n argocd \
  --for=jsonpath='{.status.health.status}'=Healthy \
  application/playground --timeout=600s

echo "Waiting for the Playground Deployment..."
"${KUBECTL[@]}" wait -n dev --for=create deployment/playground --timeout=300s
"${KUBECTL[@]}" rollout status -n dev deployment/playground --timeout=300s
"${KUBECTL[@]}" get service playground -n dev
"${KUBECTL[@]}" get ingress playground -n dev

ENDPOINTS="$("${KUBECTL[@]}" get endpoints playground -n dev \
  -o jsonpath='{.subsets[*].addresses[*].ip}')"
if [[ -z "$ENDPOINTS" ]]; then
  echo "Error: Service 'playground' has no ready endpoints." >&2
  exit 1
fi

echo "Testing the Playground HTTP endpoint..."
RESPONSE="$(curl -fsS --connect-timeout 5 --max-time 10 \
  --retry 30 --retry-connrefused --retry-delay 2 "$APP_URL/")"
printf 'Application response: %s\n' "$RESPONSE"
echo
echo "Application: http://localhost:8888/"
echo "Argo CD UI: run 'make ui', then open https://localhost:8080 (user: admin)"
echo "Argo CD password: run 'make password'"
