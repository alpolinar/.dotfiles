# AGENTS.md

Repository guide for AI coding agents working in this dotfiles repo.

## Overview

This repository manages cross-platform, multi-profile dotfiles using **chezmoi** (dotfiles, templating, conditional ignores, external repos, and bootstrap scripts), **native OS package managers** (`brew` CLI on macOS; `pacman`, `apt`, or `dnf` on Linux), and **mise** (for global `node = "lts"` and per-project language runtimes only).

Supported targets:
- **macOS (`darwin`)** with profile `personal` (core terminal stack + Colima/Docker + AeroSpace) or `work` (core terminal stack only; IT/Iru-managed with no `sudo`)
- **Linux (`linux`)** (`pacman`, `apt`, or `dnf`, defaulting `profile` to `"personal"` with no prompt; Omarchy detected via `is_omarchy`)

## Repository Structure

- `.chezmoiroot` points chezmoi to `home/`. **Always edit managed dotfiles under `home/`**, using chezmoi naming conventions (`dot_config/`, `dot_gitconfig.tmpl`, `*.tmpl`).
- `home/.chezmoi.toml.tmpl` — Prompts for `profile` (`personal` | `work`) on `darwin` only (defaults to `"personal"` on `linux`), detects `distro` (`.chezmoi.osRelease.id` on Linux, `"macos"` on macOS) and `pkg_manager` (`brew`, `pacman`, `apt`, `dnf`), and sets `is_omarchy` (`stat "/usr/share/omarchy"`).
- `home/.chezmoiignore` — Filters OS-specific and profile-specific files and scripts (`.chezmoiscripts/darwin/**`, `.chezmoiscripts/linux/**`, `.config/aerospace/**`, `.config/kitty/**`, `.config/foot/**`, `.colima/**`, `.docker/config.json`). `kitty` is deployed on macOS and non-Omarchy Linux (e.g., CachyOS); `foot` is deployed on Omarchy (`is_omarchy == true`); `.config/aerospace/**`, `.colima/**`, and `.docker/config.json` are deployed on `darwin/personal` only.
- `home/.chezmoiexternal.toml` — Declares external git repositories (Tmux Plugin Manager at `~/.tmux/plugins/tpm`).
- `home/.chezmoidata/packages.yaml` — Single source of truth for all packages across `darwin.common`, `darwin.personal`, `darwin.work`, `linux.pacman`, `linux.pacman_non_omarchy`, `linux.apt`, and `linux.dnf`.
- `home/dot_config/kitty/kitty.conf.tmpl` — Kitty config shared across macOS and non-Omarchy Linux, templating the `shell` path (`/opt/homebrew/bin/fish` or `/usr/local/bin/fish` on `darwin`, `/usr/bin/fish` on `linux`).
- `home/dot_config/mise/config.toml.tmpl` — Global `mise` config containing `[tools] node = "lts"` everywhere, plus `pnpm = "10"` and Node idiomatic/legacy version-file `[settings]` on `darwin/work` (no `[bootstrap.packages]`).
- `home/.chezmoiscripts/` — Lifecycle scripts:
  - `darwin/run_onchange_before_10-install-packages.sh.tmpl` — Installs missing Homebrew formulae and casks from `packages.darwin.common` + `packages.darwin.<profile>` via native `brew install`, with Iru / no-`sudo` guards for Work Macs.
  - `linux/run_onchange_before_10-install-packages.sh.tmpl` — Dispatches on `pkg_manager` (`pacman`, `apt`, or `dnf`) to check installed packages and install only missing ones from `packages.linux.<pkg_manager>` (plus `pacman_non_omarchy` when `not .is_omarchy`).
  - `run_onchange_after_15-mise-tools.sh.tmpl` — Shared across macOS and Linux; uses package-manager `mise` (`/opt/homebrew/bin/mise` on macOS, `/usr/bin/mise` on Arch/Omarchy/CachyOS), falls back to `mise.run` only on non-macOS distros lacking `mise`, trusts `~/.config/mise/config.toml`, and runs `mise install --yes`.
  - `run_once_after_30-setup-tmux.sh.tmpl` — Headlessly installs tmux plugins via TPM.

## Key Conventions & Constraints

1. **Adding or removing packages:**
   - Edit `home/.chezmoidata/packages.yaml` only. Both `home/.chezmoiscripts/darwin/run_onchange_before_10-install-packages.sh.tmpl` (macOS) and `home/.chezmoiscripts/linux/run_onchange_before_10-install-packages.sh.tmpl` (Linux) read from it and hash it in `run_onchange_` scripts.
   - On `pacman` systems (Arch/CachyOS/Omarchy), keep `pacman -Q` checks in the install script because virtual providers (e.g., Omarchy's `mise-bin` provides `mise`) satisfy package names.
2. **Work Mac (Iru + Homebrew, no `sudo`) invariants:**
   - Never reintroduce `mise` `[bootstrap.packages]` (`"brew:*"`) or `curl | sh` installers (neither for Homebrew nor for `mise`) on `darwin` without admin/`sudo` guards.
   - Preserve the `HAS_SUDO` check, Iru existing-app/font skip checks, `--appdir="${HOME}/Applications"` fallback, `.pkg` cask skip, `NONINTERACTIVE=1`, and non-fatal cask warning behavior in `darwin/run_onchange_before_10-install-packages.sh.tmpl`.
3. **Omarchy & CachyOS rules:**
   - Preserve the `is_omarchy` conditional `include=~/.local/state/omarchy/current/theme/foot.ini` in `home/dot_config/foot/foot.ini.tmpl` so Omarchy's live theme switcher keeps working without breaking non-Omarchy Linux.
   - Keep `kitty` deployed for non-Omarchy Linux (`CachyOS`) and ignored on Omarchy (`is_omarchy == true`).
   - Do **not** manage `~/.config/git/config` — Omarchy stores its git defaults, user identity, and `gh` credential helper there. Shared Git defaults (and automatic `gh` credential helper setup when `gh` is installed) belong in `home/dot_gitconfig.tmpl` (without `[user]` name/email).
4. **Global `mise` runtimes:**
   - Keep `home/dot_config/mise/config.toml.tmpl` minimal: `[tools] node = "lts"` everywhere (required by LazyVim Mason LSP), plus `pnpm = "10"` and the Node idiomatic/legacy version-file `[settings]` gated to `darwin/work`. Other runtimes should remain per-project.
5. **Untracked local overrides:**
   - `~/.config/fish/config.local.fish` and `~/.gitconfig.local` are intentionally untracked by chezmoi. Do not add them to `home/`.
6. **Deprecated directories:**
   - `nix/` at the repository root is a deprecated legacy config kept for reference. Do not wire it into chezmoi or modify it unless explicitly requested.

## Verification

When modifying templates, `.chezmoiignore`, or scripts, verify all OS, package manager, and profile combinations (`darwin/personal`, `darwin/work`, `linux` with `pacman` + `is_omarchy` true/false, `apt`, `dnf`) using `chezmoi execute-template` with `--override-data` and `bash -n` on rendered scripts.
