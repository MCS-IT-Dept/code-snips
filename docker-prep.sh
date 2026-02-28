#!/usr/bin/env bash
set -euo pipefail

# Install Docker Engine (official repo) on Ubuntu

if [[ "$(id -u)" -eq 0 ]]; then
  echo "Please run this script as a normal user (it will use sudo as needed)."
  exit 1
fi

echo "==> Removing potentially conflicting packages (if present)..."
CONFLICTING_PKGS=(
  docker.io
  docker-compose
  docker-compose-v2
  docker-doc
  podman-docker
  containerd
  runc
)

# Remove only what's installed
TO_REMOVE=()
for pkg in "${CONFLICTING_PKGS[@]}"; do
  if dpkg -s "$pkg" &>/dev/null; then
    TO_REMOVE+=("$pkg")
  fi
done

if (( ${#TO_REMOVE[@]} > 0 )); then
  sudo apt-get remove -y "${TO_REMOVE[@]}"
else
  echo "    No conflicting packages installed."
fi

echo "==> Updating apt and installing prerequisites..."
sudo apt-get update
sudo apt-get install -y ca-certificates curl

echo "==> Setting up Docker APT keyring..."
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL "https://download.docker.com/linux/ubuntu/gpg" -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

echo "==> Adding Docker APT repository..."
UBUNTU_CODENAME="$(
  . /etc/os-release
  echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}"
)"

sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: ${UBUNTU_CODENAME}
Components: stable
Signed-By: /etc/apt/keyrings/docker.asc
EOF

echo "==> Updating apt indexes..."
sudo apt-get update

echo "==> Installing Docker packages..."
sudo apt-get install -y \
  docker-ce \
  docker-ce-cli \
  containerd.io \
  docker-buildx-plugin \
  docker-compose-plugin

echo "==> Enabling and starting Docker..."
sudo systemctl enable --now docker

echo "==> Docker status:"
sudo systemctl --no-pager status docker

echo "==> Done. Try: docker version && docker compose version"
