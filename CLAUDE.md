# About

This is my NixOS flake. It is not yet complete.

I use a dendritic pattern with flake-parts and wrapper-modules. Import-tree is used to simplify imports. I also have a separate flake with a Neovim configuration, which is imported here. 

I support two hosts:
- A laptop running NixOS
- An M1 macbook pro using nix-darwin

# Structure

`flake.nix` declares all inputs and a single output expression: `inputs.import-tree ./modules`. Import-tree recursively imports every `.nix` file under `modules/`, so adding a file is enough to register it — no explicit import list anywhere.

Cross-platform feature modules export the same module body as BOTH `flake.nixosModules.<name>` and `flake.darwinModules.<name>`. Linux-only options (e.g. `programs.zsh.autosuggestions.enable`) are gated behind `lib.optionalAttrs pkgs.stdenv.isLinux`. Wrapper-modules `wrap` calls happen in `perSystem` and the resulting packages are referenced via `self.packages.${pkgs.stdenv.hostPlatform.system}.my<Tool>`.

## modules/systems.nix

Declares `systems = [ "x86_64-linux" "aarch64-darwin" ]`, which drives all `perSystem` evaluations in flake-parts.

## modules/common/

Cross-platform modules used by both NixOS and Darwin:
- `nix.nix` — exports `nixosModules.nixSettings` and `darwinModules.nixSettings` (nix daemon experimental-features, GC, allowUnfree). Each platform adds its own GC scheduling shape (`nix.gc.dates` on NixOS, `nix.gc.interval` on Darwin).
- `darwin-modules-option.nix` — flake-parts plumbing that declares `options.flake.darwinModules` as a `lazyAttrsOf deferredModule`, so multiple feature modules can each contribute a `flake.darwinModules.<name>` and have them merged. Without this, flake-parts errors with "option `flake.darwinModules' is defined multiple times".

## modules/system/

NixOS-only system-level modules. Each exports a `flake.nixosModules.<name>`:
- `base.nix` — locale, fonts, audio (PipeWire), graphics, common services (openssh, printing, udisks2, gvfs), basic system packages
- `networking.nix` — NetworkManager, Eduroam profile, resolved
- `bluetooth.nix` — Blueman, BLE
- `virtualization.nix` — Docker, VirtualBox, libvirtd, KVM
- `syncthing.nix` — Syncthing service

## modules/features/

Feature modules. Most export both a `perSystem.packages.<name>` (the wrapped tool, built via wrapper-modules) and a module (`flake.nixosModules.<name>`, sometimes also `flake.darwinModules.<name>`).

### shell/
All shell modules are cross-platform — they export both `nixosModules.<x>` and `darwinModules.<x>`.
- `zsh.nix` — `packages.myZsh` + `packages.myOhMyPosh` (oh-my-posh prompt, fzf, fzf-tab, zoxide, eza as `ls`, bat as `cat`); module sets `users.users.simon.shell` and enables `programs.zsh` (option: `shells.zsh.enable`). Autosuggestions and syntax highlighting are sourced by the wrapper. It does not read `~/.zshrc` or `~/.zprofile`, so host-specific `PATH` entries go in the host's `configuration.nix`.
- `nushell.nix` — `packages.myNushell` + module installs it alongside `carapace` (option: `shells.nushell.enable`).
- `tmux.nix` — `packages.myTmux` (gruvbox, vi keys; pbcopy/wl-copy selected by platform) + module installs it (option: `term.tmux.enable`).
- `direnv.nix` — `programs.direnv + nix-direnv`.
- `term.nix` — `gh`, `claude-code`, `ripgrep`, `fzf`, `nh` in systemPackages, plus `comma` with a prebuilt nix-index database (via the `nix-index-database` flake input).

### dev/
- `neovim.nix` — cross-platform. Installs Neovim for the current platform. Exports `nixosModules.neovim` and `darwinModules.neovim`.
- `_nvf-configuration.nix` — Neovim configuration through the NVF framework (github:notashelf/nvf) with docs at https://nvf.notashelf.dev.
- `development.nix` — cross-platform base dev tools (helix, rustup, gcc, lazygit, stylua, tree-sitter, harper, nodejs-slim, jdk, fd, gnumake; options: `development.python.enable` for Python toolchains). The NixOS module also installs `vscode-fhs` and `kdePackages.qtdeclarative`; the Darwin module installs `vscode`. Exports `nixosModules.development` and `darwinModules.development`.
- `_scripts.nix` — custom scripts (`format`) and their dependencies (`jq`, `libxml2`), imported by `development.nix`.
- `git.nix` — cross-platform git tooling (`gh`, `delta`, `meld`). Exports `nixosModules.git` and `darwinModules.git`.

### ai/
- `local-ai.nix` — cross-platform local coding agent. `packages.llmServe` (`llm-serve`: llama.cpp on port 8080, started manually; loads one model at a time and downloads it on first use) + `packages.myOpencode` (OpenCode restricted to those models, switch with `/models`). Both are generated from the `models` list at the top of the file. Exports `nixosModules.localAi` and `darwinModules.localAi`; only imported on `mbp-simon`.

### desktop/
Apps grouped by purpose. Importing a module turns it on (no enable options).
- `apps.nix` — cross-platform everyday apps (`spotify`, `obsidian`, `bitwarden-desktop`, Firefox: `programs.firefox` on NixOS, Homebrew cask on Darwin). Exports `nixosModules.apps` and `darwinModules.apps`.
- `work.nix` — cross-platform work apps (`slack`, `zoom-us`; `linear` on Darwin only). Exports `nixosModules.work` and `darwinModules.work`.
- `personal.nix` — cross-platform personal apps (`discord`). Exports `nixosModules.personal` and `darwinModules.personal`.
- `photos.nix` — Linux-only photo tools. Exports `nixosModules.photos`.
- `kitty.nix` — `packages.myKitty` + `nixosModules.kitty` (installs `myKitty` via `environment.systemPackages`)
- `ghostty.nix` — `packages.myGhostty` (ghostty wrapped via `symlinkJoin` + `makeWrapper` with `--config-file=` pointing at a nix-store config; GruvboxDark theme) + `nixosModules.ghostty` (installs `myGhostty` via `environment.systemPackages`)

### wm/
Linux-only. Do not import on Darwin.
- `niri.nix` — `packages.myNiri` + `nixosModules.niri`
- `noctalia.nix` — `packages.myNoctalia` + `nixosModules.noctalia`
- `hyprland.nix` — `nixosModules.hyprland`
- `utils.nix` — `nixosModules.wmUtils` (thunar, pdfpc, dunst)

## modules/hosts/

Each host subdirectory has a `default.nix` that registers the top-level configuration output, and a `configuration.nix` that defines the corresponding module.

### laptop/
NixOS on a Lenovo laptop (x86_64-linux).
- `default.nix` — defines `flake.nixosConfigurations.laptop`
- `configuration.nix` — defines `flake.nixosModules.laptopConfiguration` (imports hardware, nixSettings, base, all feature modules; hostname: laptop-nix)
- `hardware.nix` — defines `flake.nixosModules.laptopHardware` (filesystems, kernel modules, Intel microcode)

Rebuild: `sudo nixos-rebuild switch --flake ~/nixos#laptop`

### mbp-simon/
nix-darwin on an M1 MacBook Pro (aarch64-darwin).
- `default.nix` — defines `flake.darwinConfigurations.mbp-simon`
- `configuration.nix` — defines `flake.darwinModules.mbpSimonConfiguration`. Imports the cross-platform `darwinModules.{nixSettings, term, direnv, zsh, tmux, neovim, development, git, apps, work, localAi}`. Does NOT import Linux-only modules (system/, wm/).

Note: these (usually) don't work with the rebuild command and need to be run directly in the terminal
Initialize: `nix run nix-darwin --extra-experimental-features "nix-command flakes" -- switch --flake .#mbp-simon`
Rebuild: `sudo darwin-rebuild switch --flake .#mbp-simon`
