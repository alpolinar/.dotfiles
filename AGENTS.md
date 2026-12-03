# AGENTS.md

Repository guide for AI coding agents working in this dotfiles repo.

## Overview

This repository manages cross-platform, multi-profile dotfiles using **chezmoi** (dotfiles, templating, conditional ignores, external repos, and bootstrap scripts) and **mise** (Homebrew package bootstrapping on macOS + per-project language runtimes).

Supported targets:
- **macOS (`darwin`)** with profile `personal` or `work`
- **Linux (`linux`)** (`pacman`, `apt`, or `dnf`) with profile `personal` (and optional Omarchy theming via `is_omarchy`)

## Repository Structure

- `.chezmoiroot` points chezmoi to `home/`. **Always edit managed dotfiles under `home/`**, using chezmoi naming conventions (`dot_config/`, `dot_gitconfig.tmpl`, `*.tmpl`).
- `home/.chezmoi.toml.tmpl` — Prompts for `profile` (`personal` | `work`), detects `distro` (`.chezmoi.osRelease.id` on Linux, `"macos"` on macOS) and `pkg_manager` (`brew`, `pacman`, `apt`, `dnf`), and sets `is_omarchy` (`stat "/usr/share/omarchy"`).
- `home/.chezmoiignore` — Filters OS-specific and profile-specific files and scripts (`.chezmoiscripts/darwin/**`, `.chezmoiscripts/linux/**`, `.config/kitty/**`, `.config/foot/**`, `.config/rift/**`, `.config/yazi/**`, `.colima/**`, `.docker/config.json`).
- `home/.chezmoiexternal.toml` — Declares external git repositories (Tmux Plugin Manager at `~/.tmux/plugins/tpm`).
- `home/.chezmoidata/packages.yaml` — Single source of truth for all packages across `darwin.common`, `darwin.personal`, `darwin.work`, `linux.pacman`, `linux.apt`, and `linux.dnf`.
- `home/.chezmoiscripts/` — Lifecycle scripts:
  - `darwin/run_onchange_after_10-mise-bootstrap.sh.tmpl` — Installs Homebrew + standalone `mise`, trusts `~/.config/mise/config.toml`, runs `mise bootstrap packages apply --yes` and `mise install --yes`.
  - `darwin/run_once_after_20-setup-macos.sh.tmpl` — Installs/starts `rift` launchd service on `personal` Mac only.
  - `linux/run_onchange_before_10-install-packages.sh.tmpl` — Dispatches on `pkg_manager` (`pacman`, `apt`, or `dnf`) to check installed packages and install only missing ones from `packages.linux.<pkg_manager>`.
  - `linux/run_onchange_after_15-mise-tools.sh.tmpl` — Installs standalone `mise` via `mise.run` if missing (e.g., on `apt`/`dnf`), trusts `~/.config/mise/config.toml`, and runs `mise install --yes`.
  - `run_once_after_30-setup-tmux.sh.tmpl` — Headlessly installs tmux plugins via TPM.

## Key Conventions & Constraints

1. **Adding or removing packages:**
   - Edit `home/.chezmoidata/packages.yaml` only. Both `home/dot_config/mise/config.toml.tmpl` (macOS) and `home/.chezmoiscripts/linux/run_onchange_before_10-install-packages.sh.tmpl` (Linux) read from it and hash it in `run_onchange_` scripts.
   - On `pacman` systems (Arch/CachyOS/Omarchy), keep `pacman -Q` checks in the install script because virtual providers (e.g., Omarchy's `mise-bin` provides `mise`) satisfy package names.
2. **Omarchy-specific rules:**
   - Preserve the `is_omarchy` conditional `include=~/.local/state/omarchy/current/theme/foot.ini` in `home/dot_config/foot/foot.ini.tmpl` so Omarchy's live theme switcher keeps working without breaking non-Omarchy Linux.
   - Do **not** manage `~/.config/git/config` — Omarchy stores its git defaults, user identity, and `gh` credential helper there. Shared Git defaults (and automatic `gh` credential helper setup when `gh` is installed) belong in `home/dot_gitconfig.tmpl` (without `[user]` name/email).
3. **Global `mise` runtimes:**
   - Keep only `node = "lts"` in `home/dot_config/mise/config.toml.tmpl` under `[tools]` (required by LazyVim Mason LSP). Other runtimes should remain per-project.
4. **Untracked local overrides:**
   - `~/.config/fish/config.local.fish` and `~/.gitconfig.local` are intentionally untracked by chezmoi. Do not add them to `home/`.
5. **Deprecated directories:**
   - `aerospace/` and `nix/` at the repository root are deprecated legacy configs kept for reference. Do not wire them into chezmoi or modify them unless explicitly requested.

## Verification

When modifying templates, `.chezmoiignore`, or scripts, verify all OS, package manager, and profile combinations (`linux` with `pacman`/`apt`/`dnf`, `is_omarchy` true/false, `darwin/personal`, `darwin/work`) using `chezmoi execute-template` with `--override-data` and `bash -n` on rendered scripts.
