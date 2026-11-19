# AGENTS.md

Repository guide for AI coding agents working in this dotfiles repo.

## Overview

This repository manages cross-platform, multi-profile dotfiles using **chezmoi** (dotfiles, templating, conditional ignores, external repos, and bootstrap scripts) and **mise** (Homebrew package bootstrapping on macOS + per-project language runtimes).

Supported targets:
- **macOS (`darwin`)** with profile `personal` or `work`
- **Omarchy / Arch Linux (`linux`)** with profile `personal`

## Repository Structure

- `.chezmoiroot` points chezmoi to `home/`. **Always edit managed dotfiles under `home/`**, using chezmoi naming conventions (`dot_config/`, `dot_gitconfig`, `*.tmpl`).
- `home/.chezmoi.toml.tmpl` — Prompts for `profile` (`personal` | `work`) and detects Omarchy (`stat "/usr/share/omarchy"`).
- `home/.chezmoiignore` — Filters OS-specific and profile-specific files and scripts (`.chezmoiscripts/darwin/**`, `.chezmoiscripts/linux/**`, `.config/kitty/**`, `.config/foot/**`, `.config/rift/**`, `.config/yazi/**`, `.colima/**`, `.docker/config.json`).
- `home/.chezmoiexternal.toml` — Declares external git repositories (Tmux Plugin Manager at `~/.tmux/plugins/tpm`).
- `home/.chezmoidata/packages.yaml` — Single source of truth for all packages across `darwin.common`, `darwin.personal`, `darwin.work`, and `arch.pacman`.
- `home/.chezmoiscripts/` — Lifecycle scripts:
  - `darwin/run_onchange_after_10-mise-bootstrap.sh.tmpl` — Installs Homebrew + standalone `mise`, trusts `~/.config/mise/config.toml`, runs `mise bootstrap packages apply --yes` and `mise install --yes`.
  - `darwin/run_once_after_20-setup-macos.sh.tmpl` — Installs/starts `rift` launchd service on `personal` Mac only.
  - `linux/run_onchange_before_10-install-packages.sh.tmpl` — Checks `pacman -Q` for each package in `packages.arch.pacman` and installs only missing packages via `sudo pacman -S --needed --noconfirm`.
  - `linux/run_onchange_after_15-mise-tools.sh.tmpl` — Trusts `~/.config/mise/config.toml` and runs `mise install --yes`.
  - `run_once_after_30-setup-tmux.sh.tmpl` — Headlessly installs tmux plugins via TPM.

## Key Conventions & Constraints

1. **Adding or removing packages:**
   - Edit `home/.chezmoidata/packages.yaml` only. Both `home/dot_config/mise/config.toml.tmpl` (macOS) and `home/.chezmoiscripts/linux/run_onchange_before_10-install-packages.sh.tmpl` (Arch/Omarchy) read from it and hash it in `run_onchange_` scripts.
   - On Arch/Omarchy, keep `pacman -Q` checks in the install script because Omarchy uses virtual providers (e.g., `mise-bin` provides `mise`).
2. **Omarchy-specific rules:**
   - Preserve `include=~/.local/state/omarchy/current/theme/foot.ini` in `home/dot_config/foot/foot.ini` so Omarchy's live theme switcher keeps working.
   - Do **not** manage `~/.config/git/config` — Omarchy stores its git defaults, user identity, and `gh` credential helper there. Shared Git defaults belong in `home/dot_gitconfig` (without `[user]` name/email).
3. **Global `mise` runtimes:**
   - Keep only `node = "lts"` in `home/dot_config/mise/config.toml.tmpl` under `[tools]` (required by LazyVim Mason LSP). Other runtimes should remain per-project.
4. **Untracked local overrides:**
   - `~/.config/fish/config.local.fish` and `~/.gitconfig.local` are intentionally untracked by chezmoi. Do not add them to `home/`.
5. **Deprecated directories:**
   - `aerospace/` and `nix/` at the repository root are deprecated legacy configs kept for reference. Do not wire them into chezmoi or modify them unless explicitly requested.

## Verification

When modifying templates, `.chezmoiignore`, or scripts, verify all three target combinations (`linux/personal`, `darwin/personal`, `darwin/work`) using `chezmoi execute-template` with `--override-data` and `bash -n` on rendered scripts.
