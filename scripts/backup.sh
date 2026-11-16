#!/usr/bin/env bash
# Re-sync this repo from the current machine's live configs (run on the Mac).
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)"; cd ~
cp .zshrc .zprofile .bashrc .bash_profile .profile "$R/shell/mac-original/"
cp .gitconfig "$R/git/gitconfig"; cp .npmrc "$R/git/npmrc"
cp .tmux.conf "$R/tmux/tmux.conf"; cp .config/starship.toml "$R/starship/"
cp -R .config/nvim/. "$R/nvim/"; cp .config/zed/settings.json "$R/zed/"
cp .config/ghostty/config "$R/ghostty/config"; cp .config/mise/config.toml "$R/mise/"
cp .config/opencode/opencode.jsonc .config/opencode/package.json "$R/opencode/"
cp .claude/settings.json .claude/CLAUDE.md "$R/claude/"
rm -rf "$R/agents/skills"; cp -RL .agents/skills "$R/agents/skills"
brew bundle dump --file="$R/packages/Brewfile" --force
npm ls -g --depth=0 --json > "$R/packages/npm-global.json" 2>/dev/null || true
echo "Synced. Review with: git -C $R diff --stat"
