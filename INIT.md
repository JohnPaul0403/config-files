# INIT: set up John's dev environment on Windows + WSL

You are an agent on a new **Windows** machine. This repo holds John's dev-tool configs, exported from a
macOS machine. Your job is to rebuild the same environment inside **WSL2 (Ubuntu)**. Work through the
steps in order, and stop to ask John when a step needs a secret or a login. Do not guess credentials.

## Ground rules
- This repo contains **no secrets** by design. Never commit `.env` files, private keys or tokens.
- Do not run `scripts/backup.sh`. It reads macOS paths and only works on the old Mac.
- Prefer the Linux home (`~`) over `/mnt/c`. Keep projects under `~/projects` for speed.
- Git identity: `John Paul <johnpar2004@gmail.com>`.

## 0. Windows side (once)
1. Install WSL2 + Ubuntu: `wsl --install -d Ubuntu`, then reboot.
2. Install via `winget` (Windows GUI apps): Docker Desktop (enable WSL integration for Ubuntu),
   Windows Terminal, Zed, Brave or Arc, Bruno, Obsidian, Slack, Notion, Ollama, Android Studio (only if
   building Flutter/Android apps), Git for Windows.
3. Install the **FiraCode Nerd Font** on Windows and set it as the Windows Terminal font. Starship and nvim
   icons need it. Ghostty has no Windows build, so `ghostty/config` is reference only
   (theme Catppuccin Mocha, FiraCode Nerd Font 14, opacity 0.95). Mirror it in Windows Terminal.
4. In `%UserProfile%\.wslconfig`, give WSL enough memory, e.g. `[wsl2]` then `memory=8GB`.

## 0b. Read this first (added 2026-12-14, second migration: WSL machine -> new machine)
John also left a private folder named `machine-migration-2026-12-14` (it was in `C:\Users\John\` on the
old PC). It holds the secrets, project snapshots and agent memory that this public repo must never contain.
Its `HANDOFF.md` is the takeover guide; follow it together with this file.

What the old WSL machine actually ran, beyond the steps below:
- **Shell:** the live `~/.zshrc` was the oh-my-zsh one (`shell/zshrc.live`: robbyrussell theme, bun, nvm,
  railway env, linuxbrew + `tms` tmux-sessionizer), not `shell/zshrc.wsl`. John chose it, so `install.sh` links
  `zshrc.live` (it also activates mise and puts Go, cargo and opencode on PATH).
- **Extra CLIs:** railway, cloudflared (tunnel creds in `~/.cloudflared`), gh, Go in `~/.local/go`, terraform,
  lazygit, yazi, rendercv (`uv tool`), linuxbrew with `tms`, codex (`codex/config.toml`), opencode, Postman CLI.
- **Not needed:** `~/.aws` and `~/.azure` (they were links to the Windows side; John doesn't use them anymore).
- **Lists:** `packages/apt-manual.txt`, `packages/npm-global.json`, `packages/repos.txt`, `packages/skills-lock.json`.
- **Claude settings:** the live `settings.json` also had an `autoMode` block describing the amrude-ecommerce
  infrastructure. It is left out of this public repo; the full file is in the migration folder's secrets.

## 1. Clone this repo inside WSL
    git clone <this-repo-url> ~/dev-env-backup && cd ~/dev-env-backup

## 2. Run the bootstrap
    ./scripts/install.sh

It installs apt packages and the toolchains (starship, uv, bun, mise, rustup, nvm + Node 24),
global CLIs, and tpm, then symlinks configs into place. Re-running is safe.

Then `./scripts/install-sudo-extras.sh` for gh, cloudflared, Ollama and linuxbrew + `tms`.

Not automated (do these by hand, see the comments at the end of the toolchains block in `install.sh`):
Go (latest from go.dev, untar to `~/.local/go`), Terraform (release zip into `~/.local/bin`), lazygit (release
binary into `~/.local/bin`), yazi (`cargo install --force yazi-build`), rendercv (`uv tool install rendercv`).

## 3. What each folder is
| Path | Goes to | Notes |
|---|---|---|
| `shell/zshrc.wsl` | `~/.zshrc` | WSL-adapted. `shell/mac-original/` is for reference only (Homebrew, RVM, Android paths). |
| `git/gitconfig`, `git/npmrc` | `~/.gitconfig`, `~/.npmrc` | gitconfig is only name + email. |
| `tmux/tmux.conf` | `~/.tmux.conf` | Prefix is `C-s`. Then press prefix + `I` to install plugins (tpm). |
| `starship/starship.toml` | `~/.config/starship.toml` | |
| `nvim/` | `~/.config/nvim` | lazy.nvim. Run `nvim --headless "+Lazy! sync" +qa`. Needs `tree-sitter-cli` (`npm i -g tree-sitter-cli`). |
| `zed/settings.json` | Windows: `%AppData%\Zed\settings.json` | vim mode on, Rosé Pine dark / Gruvbox Dark light. |
| `tms/config.toml` | `~/.config/tms/config.toml` | tmux-sessionizer (installed via linuxbrew). |
| `mise/config.toml` | `~/.config/mise/config.toml` | Ruby 3.4. |
| `opencode/` | `~/.config/opencode/` | Then run `bun install` there. |
| `claude/` | `~/.claude/` | `settings.json`, `CLAUDE.md`. See step 4. |
| `agents/skills/` | `~/.agents/skills/` | Skills, also linked into `~/.claude/skills/`. |
| `packages/` | reference | `Brewfile` is the full macOS tool list, `npm-global.json`, `bun-global.package.json`, `versions.txt`, `repos.txt`. |
| `ssh/id_ed25519.pub` | reference | Public key only. See step 5. |

## 4. Claude Code
1. Install: `curl -fsSL https://claude.ai/install.sh | bash`, then run `claude` and log in (John does this).
2. `claude/settings.json` already enables the plugins and the `lemolab` marketplace. If plugins are missing, run
   `/plugin marketplace add anthropics/claude-plugins-official` and `/plugin marketplace add lemomo-ai/lemo-opuscar`, then install
   `frontend-design@claude-plugins-official`, `lemo-opuscar@lemolab` and `postman@claude-plugins-official`
   (see `claude/installed_plugins.json`).
3. `claude/CLAUDE.md` says Postman CLI is installed; `install.sh` installs it.

## 5. Manual steps that need John
- **SSH key / GitHub:** the private key was deliberately not copied. Either generate a new one
  (`ssh-keygen -t ed25519 -C johnpar2004@gmail.com`, then add the `.pub` at github.com/settings/keys), or have John move the
  old `~/.ssh/id_ed25519` over a secure channel. Then `chmod 600 ~/.ssh/id_ed25519`.
- **Logins:** `claude`, `codex`, `opencode`, `gh auth login`, `docker login` if needed, `postman login`.
- **Project secrets:** `.env` files were NOT backed up and must be re-created or copied by John
  (e.g. amrude, capstone_demo, demo_project).
- **Projects:** re-clone from `packages/repos.txt` into `~/projects`. Repos marked NO-REMOTE have to be copied from the old Mac.

## 6. Verify
    node -v && bun -v && uv --version && mise ls && starship --version && tmux -V && nvim --version | head -1
    git config --global user.email    # johnpar2004@gmail.com
    claude --version
Report any step that failed along with its error output. Do not mark the setup done without these checks.
