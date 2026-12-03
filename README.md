# dotfiles

Cross-platform, multi-profile dotfiles and workstation bootstrap powered by [**chezmoi**](https://www.chezmoi.io/) and [**mise**](https://mise.jdx.dev/).

Supports:
- **macOS (Personal)** — Homebrew packages via `mise bootstrap`, Kitty, Fish, LazyVim, Tmux, Colima, Yazi, Rift
- **macOS (Work)** — Homebrew packages via `mise bootstrap` + work casks (`1password-cli`, `bruno`, `mongodb-compass`), Kitty, Fish, LazyVim, Tmux, Colima
- **Linux (`pacman` / `apt` / `dnf`)** — Package-manager detection across Arch/CachyOS/Omarchy (`pacman`), Debian/Ubuntu (`apt`), and Fedora (`dnf`), Foot (with Fish, plus Omarchy live theming when `is_omarchy` is true), LazyVim, Tmux, Yazi

---

## Quick Bootstrap

On a fresh macOS or Linux machine:

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply alpolinar/.dotfiles
```

If `chezmoi` is already installed (e.g. `sudo pacman -S chezmoi` or `brew install chezmoi`):

```bash
chezmoi init --apply alpolinar/.dotfiles
```

During `chezmoi init`, you will be prompted once to select a machine profile:
- `personal` — Personal Mac or Linux
- `work` — Work Mac

Your choice (along with detected `distro`, `pkg_manager`, and `is_omarchy`) is saved locally in `~/.config/chezmoi/chezmoi.toml` (untracked).

### What Bootstrap Does

1. **Templates & deploys dotfiles** from [`home/`](./home/) based on OS and profile (`.chezmoiignore` + `.tmpl` files).
2. **Clones Tmux Plugin Manager (TPM)** to `~/.tmux/plugins/tpm` via `.chezmoiexternal.toml` and installs tmux plugins headlessly.
3. **Installs OS packages**:
   - **macOS:** Ensures Homebrew and standalone `mise` are installed, renders `~/.config/mise/config.toml` with your profile's `[bootstrap.packages]`, and runs `mise bootstrap packages apply --yes` + `mise install --yes`.
   - **Linux (`pacman` / `apt` / `dnf`):** Dispatches on the detected `pkg_manager` (`pacman`, `apt`, or `dnf`) using the corresponding list in [`home/.chezmoidata/packages.yaml`](./home/.chezmoidata/packages.yaml), skips already-installed packages (including virtual providers like Omarchy's `mise-bin`), installs missing ones, installs standalone `mise` if needed on `apt`/`dnf`, and runs `mise install --yes`. `is_omarchy` is only used for Omarchy-specific `fastfetch` modules and `foot` live theming.
4. **Post-setup (Personal Mac only):** Installs and starts the **Rift** launchd service (`rift service install` & `rift service start`). On first run, grant Accessibility permissions in **System Settings → Privacy & Security → Accessibility**, run `rift service restart`, and press `Alt + Z`.

---

## Package & Config Matrix

All packages are declared in [`home/.chezmoidata/packages.yaml`](./home/.chezmoidata/packages.yaml).

| Category | Personal Mac | Work Mac | Linux (`pacman` / `apt` / `dnf`) |
| :--- | :--- | :--- | :--- |
| **Core CLI** | `bat`, `btop`, `eza`, `fastfetch`, `fd`, `fish`, `fzf`, `gh`, `jq`, `lazydocker`, `lazygit`, `neovim`, `ripgrep`, `starship`, `tmux`, `zoxide` | Same | Per-distro official repo packages (`pacman`, `apt`, or `dnf`; `mise` installed via `pacman` or standalone `mise.run` on `apt`/`dnf`) |
| **Containers** | `colima`, `docker`, `docker-compose`, `docker-buildx` | `colima`, `docker`, `docker-compose` | Native Docker (`docker`/`docker-compose`/`docker-buildx` on `pacman`, `docker.io`/`docker-compose` on `apt`, `moby-engine`/`docker-compose` on `dnf`) |
| **Terminal & Font** | `kitty`, `font-caskaydia-cove-nerd-font` | `kitty`, `font-caskaydia-cove-nerd-font` | `foot` (launches `/usr/bin/fish`; includes Omarchy live theme when `is_omarchy` is true) |
| **Profile / OS Extras** | `yazi`, `rift` | `1password-cli`, `bruno`, `mongodb-compass` (casks) | `yazi` (on `pacman`) |
| **Global `mise` Runtimes** | `node = "lts"` (for LazyVim Mason LSP) | `node = "lts"` | `node = "lts"` |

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

### Mise

```bash
# On macOS: inspect or upgrade Homebrew packages managed by mise bootstrap
mise bootstrap packages status
mise bootstrap packages upgrade

# Per-project runtime isolation (run inside a project directory)
mise use node@22
mise use python@3.13
```

### Tmux

TPM is automatically cloned to `~/.tmux/plugins/tpm` and plugins are installed on bootstrap. To manually install or update plugins inside `tmux`, press `<prefix> + I` (configured prefix: `Ctrl+Space`).

---

## Deprecated Directories

The following directories remain in the repository for historical reference only and are **deprecated** (not managed by chezmoi):

- [`aerospace/`](./aerospace/) — Legacy macOS AeroSpace window manager config (replaced by `rift` on Personal Mac and Hyprland on Omarchy).
- [`nix/`](./nix/) — Legacy Nix / Home Manager flake experiment (replaced by `chezmoi` + `mise`).
