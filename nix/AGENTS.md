# AGENTS.md – Nix Home Manager Configuration

## Repository Purpose
Personal macOS development environment configuration using Nix flakes and Home Manager.
This is a **declarative configuration repository**, not an application to build or test.

## Key Files and Roles

| File | Purpose |
|------|---------|
| `flake.nix` | Nix flake definition; declares inputs (nixpkgs, home-manager) and builds the configuration |
| `home.nix` | Home Manager configuration module; declares packages, programs, shell config, and environment |
| `flake.lock` | Nix lockfile; pins nixpkgs and home-manager versions |

## Important Conventions

### Nix Syntax & Evaluation
- Edits to `home.nix` must maintain valid Nix syntax (`.nix` files are expressions, not imperative scripts)
- All paths, attribute names, and values are evaluated at build time
- The `with pkgs; [ ... ]` syntax in `home.packages` unpacks packages; order does not matter but syntax must be exact

### Home Manager Specifics
- `home.nix` is the primary module loaded by Home Manager (via `flake.nix`)
- Changes take effect only after running `nix run github:nix-community/home-manager -- switch --flake .#nickstrijbos` from this directory; a bare `home-manager switch` is not the activation command for this setup
- OpenCode is intentionally added to PATH via `programs.zsh.initContent` and `home.sessionPath` to persist across shell sessions
- State version in `home.nix` must match the Home Manager version; do not change without understanding implications

### Environment Packages & Programs
- Packages are declared in `home.packages`, programs in `programs.*` sections
- `nodejs` in `home.packages` provides `node`, `npm`, and `npx`; do not add separate npm/npx packages
- Unfree packages are allowed via `nixpkgs.config.allowUnfree`—required for Terraform's BSL license
- Shell aliases and init scripts are configured via `programs.zsh.shellAliases` and `programs.zsh.initContent`

## Nix Installation (do not change casually)
- This machine uses UPSTREAM Nix 2.36.1 (not Determinate) on an UNENCRYPTED `Nix Store` APFS volume mounted at `/nix`.
- Never reinstall with the Determinate installer, and never enable encryption on the volume. Determinate-specific settings (FlakeHub, `determinate-nixd`) no longer exist.
- Always install with `NIX_VOLUME_DO_ENCRYPT=0`, `NIX_BUILD_GROUP_ID=30000`, and `NIX_FIRST_BUILD_UID=30001`. The nixos.org defaults (350/351) collide with BeyondTrust/Avecto users.
- FileVault cannot be disabled and volumes cannot be decrypted in place: Jamf rejects it (`diskutil` error -69889).
- Agents cannot run `sudo` (no TTY). Give the user the commands to run instead.
- Do not edit `/etc/nix/nix.conf` from this repo. It only sets `build-users-group` and `experimental-features`.
- The full reinstall procedure and troubleshooting are in `README.md` ("Install Nix on this Mac" and "Troubleshooting").

## Validation & Verification
- Check Nix syntax: `nix flake check` (if flake supports it) or `nix-instantiate --parse flake.nix`
- Preview changes: `nix run github:nix-community/home-manager -- -n switch --flake .#nickstrijbos`
- No tests or build artifacts; correctness is verified by Home Manager evaluation

## System Target
- **OS:** macOS
- **Architecture:** aarch64-darwin (Apple Silicon)
- **User:** `nickstrijbos` at `/Users/nickstrijbos`
