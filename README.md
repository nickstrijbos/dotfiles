# dotfiles

Personal macOS (Apple Silicon) configuration.

## Layout

| Path | Contents |
|------|----------|
| `nix/` | Nix flake + Home Manager config (packages, zsh, aliases). See `nix/README.md` for usage and the Nix install procedure for this MDM-managed Mac. |

## Set up on a machine

1. Install Nix first (unencrypted store volume, custom build IDs): follow "Install Nix on this Mac" in `nix/README.md`.
2. Clone the repo and link the Nix config to where the shell aliases expect it:

   ```sh
   git clone git@github.com:nickstrijbos/dotfiles.git ~/dotfiles
   mkdir -p ~/.config
   ln -s ~/dotfiles/nix ~/.config/nix
   ```

3. Apply it:

   ```sh
   cd ~/.config/nix
   nix run home-manager -- switch --flake ~/.config/nix#nickstrijbos
   ```

After that the `hm` and `hmu` aliases are available in new terminals.

## Working on the config

The flake lives inside this git repo, so Nix only sees **tracked** files. After editing, run `git add` (or commit) before `hm`, and commit `flake.lock` after `hmu`.
