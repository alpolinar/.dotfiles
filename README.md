# dotfiles

Cross-platform, multi-profile dotfiles and terminal environment bootstrap powered by [**chezmoi**](https://www.chezmoi.io/), native OS package managers (**Homebrew** / **`pacman`** / `apt` / `dnf`), and [**mise**](https://mise.jdx.dev/) (for language runtimes only).

Supports:
- **macOS (Personal)** — Core terminal stack + Colima/Docker (`colima`, `docker`, `docker-compose`, `docker-buildx`) + AeroSpace (`nikitabobko/tap/aerospace`) via native `brew install`, Kitty, Fish, LazyVim, Tmux
- **macOS (Work — Iru / no-`sudo`)** — Core terminal stack via pre-installed Homebrew (zero `curl | sh`, no `sudo` required, skips Iru-installed apps), Kitty, Fish, LazyVim, Tmux
- **Linux (`pacman` / `apt` / `dnf`)** — Package-manager detection across Arch/CachyOS (`kitty` + `ttf-cascadia-code-nerd`), Omarchy (`foot` with live theming when `is_omarchy` is true + `ttf-cascadia-code-nerd`), Debian/Ubuntu (`apt`), and Fedora (`dnf`)

---

## Quick Bootstrap

### macOS (Personal & Iru-managed Work Mac)

Install `chezmoi` via Homebrew (no `curl | sh` required):

```bash
brew install chezmoi
chezmoi init --apply alpolinar/.dotfiles
```

During `chezmoi init` on macOS, you will be prompted once to select a machine profile:
- `personal` — Personal Mac (core terminal stack + Colima/Docker + AeroSpace)
- `work` — Work Mac (core terminal stack only; Iru & no-`sudo` safe)

### Linux (Omarchy / CachyOS / `apt` / `dnf`)

If `chezmoi` is already installed (e.g., `sudo pacman -S chezmoi`):

```bash
chezmoi init --apply alpolinar/.dotfiles
```

Or on a fresh Linux machine:

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply alpolinar/.dotfiles
```

Linux requires **no interactive profile prompt** (`profile` defaults to `"personal"`, while `distro`, `pkg_manager`, and `is_omarchy` are auto-detected). Your choices are saved locally in `~/.config/chezmoi/chezmoi.toml` (untracked).

### What Bootstrap Does

1. **Installs OS packages** (before deploying dotfiles, so `gh` is present when `~/.gitconfig` renders):
   - **macOS:** Runs native `brew install --formula` and `brew install --cask` for missing packages in [`home/.chezmoidata/packages.yaml`](./home/.chezmoidata/packages.yaml). On no-`sudo` Work Macs, it skips Homebrew self-installation if missing, skips `.pkg` casks and Iru-installed apps in `/Applications`, falls back to `~/Applications` if `/Applications` is read-only, and runs casks with `NONINTERACTIVE=1`.
   - **Linux (`pacman` / `apt` / `dnf`):** Dispatches on `pkg_manager` using [`home/.chezmoidata/packages.yaml`](./home/.chezmoidata/packages.yaml), skips already-installed packages (including virtual providers like Omarchy's `mise-bin`), adds `kitty` when `is_omarchy` is `false` (e.g., CachyOS), and installs only missing packages.
2. **Templates & deploys dotfiles** from [`home/`](./home/) based on OS, `profile`, and `is_omarchy` (`.chezmoiignore` + `.tmpl` files).
3. **Clones Tmux Plugin Manager (TPM)** to `~/.tmux/plugins/tpm` via `.chezmoiexternal.toml` and installs tmux plugins headlessly.
4. **Installs global `mise` runtimes (`node = "lts"`, plus `pnpm = "10"` on `darwin/work`):** Runs `mise trust ~/.config/mise/config.toml` and `mise install --yes` using Homebrew `mise` on macOS or package-manager `mise` on Linux (only falling back to `mise.run` on non-macOS distros lacking `mise`).

---

## Package & Config Matrix

All packages are declared in [`home/.chezmoidata/packages.yaml`](./home/.chezmoidata/packages.yaml).

| Category | Personal Mac | Work Mac (Iru / no-`sudo`) | ThinkPad (Omarchy) | Desktop (CachyOS) |
| :--- | :--- | :--- | :--- | :--- |
| **Core Terminal Stack** | `bat`, `eza`, `fastfetch`, `fd`, `fish`, `fzf`, `gh`, `lazygit`, `mise`, `neovim`, `ripgrep`, `starship`, `tmux`, `zoxide` | Same | `bat`, `eza`, `fastfetch`, `fd`, `fish`, `fzf`, `github-cli`, `lazygit`, `mise` (`mise-bin`), `neovim`, `ripgrep`, `starship`, `tmux`, `zoxide` | Same (`mise`) |
| **Terminal & Font** | `kitty`, `font-caskaydia-cove-nerd-font` | `kitty`, `font-caskaydia-cove-nerd-font` | `foot` (live theme via `is_omarchy`), `ttf-cascadia-code-nerd` | `kitty`, `ttf-cascadia-code-nerd` |
| **Profile Extras** | `colima`, `docker`, `docker-buildx`, `docker-compose`, `nikitabobko/tap/aerospace` (AeroSpace) | *(managed via Iru / Homebrew outside dotfiles)* | *(configured per machine)* | *(configured per machine)* |
| **Global `mise` Runtimes** | `node = "lts"` (for LazyVim Mason LSP) | `node = "lts"`, `pnpm = "10"` + Node version-file `[settings]` | `node = "lts"` | `node = "lts"` |

All other language runtimes (Python, Go, Rust, project-specific Node versions, etc.) are intentionally kept out of global `mise` config so they stay isolated per project via project-local `mise.toml`.

---

## Machine-Specific Local Overrides (Untracked)

### Fish Shell (`~/.config/fish/config.local.fish`)

`~/.config/fish/config.fish` automatically sources `~/.config/fish/config.local.fish` at the end if the file exists. **This file is intentionally untracked by chezmoi**, so you can keep machine-only `PATH` entries, environment variables, or aliases there without dirtying the repo.

Example `~/.config/fish/config.local.fish`:

```fish
# Machine-specific PATHs
fish_add_path -g \
    "$HOME/.antigravity/antigravity/bin" \
    "$HOME/.antigravity-ide/antigravity-ide/bin"

# Machine-specific environment variables
set -gx WORK_DIR "$HOME/Work"
```

Fish also automatically loads any untracked `*.fish` files you drop into `~/.config/fish/conf.d/`.

### Git Identity (`~/.gitconfig.local`)

`~/.gitconfig` sets sensible Git defaults (rebase on pull, histogram diffs, `rerere`, common aliases), automatically configures the `gh auth git-credential` helper for `github.com` and `gist.github.com` when `gh` is installed, avoids hardcoding `user.name` or `user.email`, and includes `~/.gitconfig.local` at the end.

- **On Omarchy:** `~/.config/git/config` already stores your Git identity and `gh` credential helper; `~/.gitconfig` layers on top without overwriting it.
- **On macOS (or fresh Linux):** Create `~/.gitconfig.local` (untracked) with your machine's identity:
  ```ini
  [user]
      name = Your Name
      email = your@email.com
  ```

---

## Day-to-Day Usage

### Chezmoi

```bash
# Preview pending changes before applying
chezmoi diff

# Apply repo changes (and re-run any modified package scripts)
chezmoi apply

# Pull latest dotfiles from GitHub and apply
chezmoi update

# Edit a managed file in the chezmoi source tree
chezmoi edit ~/.config/fish/config.fish

# Re-prompt for machine profile
chezmoi init --prompt
```

### Packages & Mise

```bash
# Upgrade OS packages
brew upgrade                  # macOS
sudo pacman -Syu              # Omarchy / CachyOS

# Per-project runtime isolation (run inside a project directory)
mise use node@22
mise use python@3.13
```

### Tmux

TPM is automatically cloned to `~/.tmux/plugins/tpm` and plugins are installed on bootstrap. To manually install or update plugins inside `tmux`, press `<prefix> + I` (configured prefix: `Ctrl+Space`).

---

## Deprecated Directories

The following directories remain in the repository for historical reference only and are **deprecated** (not managed by chezmoi):

- [`nix/`](./nix/) — Legacy Nix / Home Manager flake experiment (replaced by `chezmoi` + `mise`).
