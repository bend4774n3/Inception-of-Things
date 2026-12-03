#!/usr/bin/env bash
# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    install.sh                                         :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: zbendahh <zbendahh@student.42.fr>          +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/12/01 09:19:34 by zbendahh          #+#    #+#              #
#    Updated: 2026/12/01 09:19:35 by zbendahh         ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

set -euo pipefail

K3D_VERSION="${K3D_VERSION:-v5.9.0}"

if [[ "$EUID" -eq 0 ]]; then
  SUDO=()
else
  command -v sudo >/dev/null 2>&1 || {
    echo "Error: sudo is required to install system packages." >&2
    exit 1
  }
  SUDO=(sudo)
fi

PACKAGES=()
if ! command -v docker >/dev/null 2>&1; then
  PACKAGES+=(docker.io)
fi
if ! command -v curl >/dev/null 2>&1; then
  PACKAGES+=(curl)
fi
if [[ ! -r /etc/ssl/certs/ca-certificates.crt ]]; then
  PACKAGES+=(ca-certificates)
fi

if (( ${#PACKAGES[@]} > 0 )); then
  command -v apt-get >/dev/null 2>&1 || {
    echo "Error: apt-get is required to install ${PACKAGES[*]}." >&2
    exit 1
  }
  echo "Installing required system packages: ${PACKAGES[*]}"
  "${SUDO[@]}" apt-get update
  "${SUDO[@]}" apt-get install -y "${PACKAGES[@]}"
fi

TARGET_USER="${SUDO_USER:-${USER:-$(id -un)}}"
if ! getent group docker >/dev/null 2>&1; then
  "${SUDO[@]}" groupadd docker
fi

if [[ "$TARGET_USER" != root ]] && ! id -nG "$TARGET_USER" | grep -qw docker; then
  "${SUDO[@]}" usermod -aG docker "$TARGET_USER"
  echo "Added $TARGET_USER to the docker group."
fi

if ! command -v kubectl >/dev/null 2>&1; then
  KVER="$(curl -fsSL https://dl.k8s.io/release/stable.txt)"
  case "$(uname -m)" in
    x86_64) KARCH=amd64 ;;
    aarch64) KARCH=arm64 ;;
    armv7l) KARCH=arm ;;
    *)
      echo "Error: unsupported architecture: $(uname -m)" >&2
      exit 1
      ;;
  esac
  TMP_BINARY="$(mktemp)"
  trap 'rm -f "$TMP_BINARY"' EXIT
  curl -fsSL -o "$TMP_BINARY" \
    "https://dl.k8s.io/release/${KVER}/bin/linux/${KARCH}/kubectl"
  "${SUDO[@]}" install -m 0755 "$TMP_BINARY" /usr/local/bin/kubectl
  rm -f "$TMP_BINARY"
fi

if ! command -v k3d >/dev/null 2>&1; then
  case "$(uname -m)" in
    x86_64) K3D_ARCH=amd64 ;;
    aarch64) K3D_ARCH=arm64 ;;
    armv7l) K3D_ARCH=arm ;;
    *)
      echo "Error: unsupported architecture: $(uname -m)" >&2
      exit 1
      ;;
  esac
  TMP_BINARY="$(mktemp)"
  trap 'rm -f "$TMP_BINARY"' EXIT
  curl -fsSL -o "$TMP_BINARY" \
    "https://github.com/k3d-io/k3d/releases/download/${K3D_VERSION}/k3d-linux-${K3D_ARCH}"
  "${SUDO[@]}" install -m 0755 "$TMP_BINARY" /usr/local/bin/k3d
  rm -f "$TMP_BINARY"
fi

if command -v systemctl >/dev/null 2>&1; then
  "${SUDO[@]}" systemctl enable --now docker
elif command -v service >/dev/null 2>&1; then
  "${SUDO[@]}" service docker start
else
  echo "Error: cannot start Docker; neither systemctl nor service is available." >&2
  exit 1
fi

echo "Docker, kubectl, and k3d are installed; Docker is running."
if [[ "$TARGET_USER" != root ]] && ! id -nG | grep -qw docker; then
  echo "Docker group access was added; setup will activate it for this session when needed."
fi
