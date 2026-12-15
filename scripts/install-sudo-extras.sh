#!/usr/bin/env bash
# Tools that need sudo: gh and cloudflared (from their apt repos), Ollama, linuxbrew + tms.
# Idempotent; safe to re-run.
set -euo pipefail
sudo -v
sudo mkdir -p -m 755 /etc/apt/keyrings

echo "== gh (GitHub CLI apt repo)"
if ! command -v gh >/dev/null; then
  curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg >/dev/null
  sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
    | sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null
fi

echo "== cloudflared (Cloudflare apt repo)"
if ! command -v cloudflared >/dev/null; then
  curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg | sudo tee /usr/share/keyrings/cloudflare-main.gpg >/dev/null
  # Cloudflare's repo uses "any" as a codename that works on every Debian/Ubuntu release.
  echo "deb [signed-by=/usr/share/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared any main" \
    | sudo tee /etc/apt/sources.list.d/cloudflared.list >/dev/null
fi

sudo apt-get update
sudo apt-get install -y gh cloudflared

echo "== ollama"
command -v ollama >/dev/null || curl -fsSL https://ollama.com/install.sh | sh

echo "== linuxbrew + tms"
if [ ! -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
  NONINTERACTIVE=1 bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv bash)"
command -v tms >/dev/null || brew install tmux-sessionizer

echo "Done. Open a new shell, then run: gh auth status"
