#!/usr/bin/env bash
# Bootstrap a WSL (Ubuntu) dev environment from this repo. Idempotent; safe to re-run.
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)"
link() { mkdir -p "$(dirname "$2")"; ln -sfn "$1" "$2"; echo "linked $2"; }

echo "== apt packages"
sudo apt-get update
sudo apt-get install -y build-essential curl git unzip zsh tmux neovim fzf fd-find jq ripgrep \
  ffmpeg imagemagick poppler-utils xclip 7zip zoxide php-cli composer pkg-config libssl-dev zlib1g-dev \
  libyaml-dev libffi-dev libreadline-dev
# Ubuntu ships fd as fdfind
mkdir -p ~/.local/bin; ln -sf "$(command -v fdfind)" ~/.local/bin/fd

echo "== toolchains"
command -v starship >/dev/null || curl -sS https://starship.rs/install.sh | sh -s -- -y -b ~/.local/bin
command -v uv       >/dev/null || curl -LsSf https://astral.sh/uv/install.sh | sh
command -v bun      >/dev/null || curl -fsSL https://bun.sh/install | bash
command -v mise     >/dev/null || curl https://mise.run | sh
command -v rustup   >/dev/null || curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
[ -d ~/.nvm ] || curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
export NVM_DIR="$HOME/.nvm"; . "$NVM_DIR/nvm.sh"; nvm install 24 && nvm alias default 24
# Go: https://go.dev/dl/ (apt's golang is usually too old). Terraform: https://developer.hashicorp.com/terraform/install
# lazygit: https://github.com/jesseduffield/lazygit/releases   yazi: cargo install --force yazi-build
# Docker: install Docker Desktop on Windows and enable WSL integration for this distro.

echo "== global CLIs"
npm i -g @nestjs/cli @wasp.sh/wasp-cli @openai/codex tree-sitter-cli cf
(command -v railway >/dev/null || bash <(curl -fsSL cli.new) || npm i -g @railway/cli || true)
# cloudflared: Cloudflare apt repo, see https://pkg.cloudflare.com/  (used for the tunnel in ~/.cloudflared)
# gh: GitHub CLI apt repo, see https://github.com/cli/cli/blob/trunk/docs/install_linux.md
curl -fsSL https://claude.ai/install.sh | bash || npm i -g @anthropic-ai/claude-code
(bun add -g omniroute || true)
(curl -fsSL https://opencode.ai/install | bash || true)
(curl -fsSL https://ollama.com/install.sh | sh || true)
# Postman CLI (to ~/.local). Skip its edits to CLAUDE.md/AGENTS.md/.zshrc: claude/CLAUDE.md already has the note.
command -v postman >/dev/null || (curl -fsSL https://dl-cli.pstmn.io/install/linux64.sh | sh -s -- --skip agent-discovery-hints,agent-plugins --no-modify-path || true)
mise use -g ruby@3.4

echo "== oh-my-zsh (the old machine's live ~/.zshrc used it, see shell/zshrc.live)"
[ -d ~/.oh-my-zsh ] || RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" || true

echo "== tmux plugin manager"
[ -d ~/.tmux/plugins/tpm ] || git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm

echo "== link configs"
link "$R/shell/zshrc.live"           ~/.zshrc
link "$R/git/npmrc"                  ~/.npmrc
link "$R/tmux/tmux.conf"             ~/.tmux.conf
link "$R/starship/starship.toml"     ~/.config/starship.toml
link "$R/nvim"                       ~/.config/nvim
link "$R/mise/config.toml"           ~/.config/mise/config.toml
link "$R/opencode/opencode.jsonc"    ~/.config/opencode/opencode.jsonc
link "$R/opencode/package.json"      ~/.config/opencode/package.json
link "$R/opencode/plugins"           ~/.config/opencode/plugins
link "$R/opencode/opencode.json"     ~/.config/opencode/opencode.json
mkdir -p ~/.codex; [ -f ~/.codex/config.toml ] || cp "$R/codex/config.toml" ~/.codex/config.toml
link "$R/claude/settings.json"       ~/.claude/settings.json
link "$R/claude/CLAUDE.md"           ~/.claude/CLAUDE.md
link "$R/agents/skills"              ~/.agents/skills
for s in "$R"/agents/skills/*/; do link "$s" ~/.claude/skills/"$(basename "$s")"; done
# gitconfig is copied (not linked) so `git config --global` can edit it
[ -f ~/.gitconfig ] || cp "$R/git/gitconfig" ~/.gitconfig

chsh -s "$(command -v zsh)" || true
echo "Then run scripts/install-sudo-extras.sh (gh, cloudflared, ollama, linuxbrew + tms)."
echo "Done. Next: see INIT.md 'Manual steps' (SSH key, logins, nvim/tmux plugin sync)."
