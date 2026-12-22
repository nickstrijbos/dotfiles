# Nix Home Manager config

Personal macOS (Apple Silicon) setup, managed with Nix flakes + Home Manager.

## Apply changes

After editing `home.nix`:

```sh
cd ~/.config/nix
nix run home-manager -- switch --flake .#nickstrijbos
```

Dry run first (builds without activating):

```sh
nix run home-manager -- -n switch --flake .#nickstrijbos
```

## Update all packages (Node, kubectl, terraform, ...)

```sh
cd ~/.config/nix
nix flake update                                      # bump flake.lock to latest nixpkgs
nix run home-manager -- switch --flake .#nickstrijbos # activate
```

Open a new terminal afterwards so the shell picks up the new versions.

## Shortcuts (work from any folder)

| Alias | Does |
|-------|------|
| `hm`  | Apply changes (`switch`) |
| `hmu` | Update all packages (`nix flake update`), then `switch` |

The aliases only exist after the first switch that includes them; open a new terminal afterwards.

## Node.js / npm

- `nodejs` in `home.nix` is the current Node LTS; `npm` and `npx` are bundled. Don't install npm separately.
- `nix flake update` gives you the newest patch/minor of that major version.
- To change major version, replace `nodejs` in `home.nix` with e.g. `nodejs_26` (pinned major) or `nodejs_latest` (newest major), then switch.
- Don't use `npm install -g npm`; the Nix store is read-only.

## Roll back

```sh
nix run home-manager -- generations   # list generations and their store paths
<store-path>/activate                 # activate an older generation
```

## Check versions

```sh
node -v && npm -v
which node   # should be ~/.nix-profile/bin/node
```

## Install Nix on this Mac (MDM / FileVault safe)

This Mac uses upstream Nix 2.36.1 on an **unencrypted** `Nix Store` APFS volume. Do not use the Determinate installer: it forces an encrypted volume, and the volume locked after an automatic macOS update (Jamf-managed FileVault, `automaticallyInstallOSUpdates`). Jamf also blocks decrypting the volume in place (`diskutil apfs decryptVolume` fails with -69889).

Custom IDs are required. The nixos.org defaults (build group GID 350, first build UID 351) collide with BeyondTrust/Avecto system users (`_avectodaemon`=350, `_defendpoint`=351). Always use GID 30000 and first UID 30001. `NIX_VOLUME_DO_ENCRYPT=0` is also required; the installer encrypts by default when FileVault is on.

Reinstall procedure (run each step in Terminal.app):

0. Back up:
   ```sh
   mkdir -p ~/nix-backup
   nix profile list > ~/nix-backup/profile-list.txt
   cp /etc/nix/nix.conf /etc/nix/nix.custom.conf ~/nix-backup/
   cp -a ~/.config/nix ~/nix-backup/nix-config
   ```
1. Remove the old Determinate install (only needed on the OLD setup; upstream uninstall differs):
   ```sh
   sudo /nix/nix-installer uninstall
   ```
   Verify: `diskutil list | grep "Nix Store"` is empty, `dscl . -list /Users | grep -c nixbld` prints 0, and `dscl . -read /Groups/nixbld` reports record not found. Then reboot. `~/.zshrc` and `~/.zprofile` are Home Manager symlinks into `/nix/store` and dangle until step 4.
2. Install upstream Nix with the required settings:
   ```sh
   export NIX_VOLUME_DO_ENCRYPT=0 NIX_BUILD_GROUP_ID=30000 NIX_FIRST_BUILD_UID=30001
   sh <(curl -L https://nixos.org/nix/install) --daemon
   ```
   Check that the plan table shows Build Group ID 30000.
3. Immediately check the volume: `diskutil info "Nix Store" | grep -iE "FileVault|Mounted"` must show `FileVault: No`. If it shows `Yes`, stop: that volume would lock again after updates. Upstream Nix has no `nix-installer uninstall`; follow the manual uninstall steps in the Nix manual (remove the `Nix Store` volume with `diskutil apfs deleteVolume`, the `nixbld` users/group, the `/etc/fstab` and `/etc/synthetic.conf` entries, and the `org.nixos.*` LaunchDaemons), reboot, and retry with `NIX_VOLUME_DO_ENCRYPT=0` exported.
4. In a fresh terminal:
   ```sh
   echo 'experimental-features = nix-command flakes' | sudo tee -a /etc/nix/nix.conf
   cd ~/.config/nix && nix run home-manager -- switch --flake ~/.config/nix#nickstrijbos
   ```
   If Home Manager reports that files would be clobbered, add `-b backup`. Then, if wanted, `nix profile install nixpkgs#python311`.
5. Verify after a reboot and after the next macOS update: `mount | grep nix` shows `/nix` mounted, `diskutil info "Nix Store" | grep FileVault` says `No`, and no locked-volume screen appears.

Differences from the old Determinate setup: no `determinate-nixd`, no FlakeHub nixpkgs registry (`nixpkgs` now resolves to `github:NixOS/nixpkgs`), and no lazy-trees, eval-cores, or FlakeHub caches. `/etc/nix/nix.conf` only sets `build-users-group` and `experimental-features`.

Before installing, optionally confirm Jamf allows unencrypted volumes. Check the container with `diskutil list` (disk3 on this Mac), then:

```sh
sudo diskutil apfs addVolume disk3 APFS NixTest
diskutil info NixTest | grep -iE "FileVault|Encrypted"   # expect FileVault: No
sudo diskutil apfs deleteVolume NixTest
```

## Troubleshooting

**`/nix` not mounted** (locked-volume screen, `nix` commands fail):

```sh
mount | grep nix
sudo launchctl kickstart -k system/org.nixos.darwin-store   # or: sudo diskutil mount "Nix Store"
launchctl print system/org.nixos.nix-daemon
```

Logs: `/usr/bin/log show` (use the full path; `log` is disabled as a name in `/etc/zshrc`).

**Installer or `nix flake update` / `hmu` is very slow:** Defender and BeyondTrust scan the hundreds of thousands of files in nixpkgs. The installer's final `nix-channel --update nixpkgs` step can look hung for 5-15 minutes. Do not Ctrl-C it; it still writes `/etc/nix/nix.conf` and installs the nix-daemon LaunchDaemon. Ask IT to exclude `/nix` from Defender real-time scanning.

**`diskutil apfs decryptVolume` fails with -69889** ("FileVault cannot be disabled in managed profile"): this is Jamf's FileVault policy. Do not try to work around it; keep the volume unencrypted from install time.

**Certificate errors** (for example when fetching from cache.nixos.org): not expected, since no TLS interception was found and Nix's built-in CA bundle works. Only if errors appear, point `ssl-cert-file` in `/etc/nix/nix.conf` at a PEM of the keychain certificates (backup at `~/nix-backup/macos-keychain.crt`), then restart the daemon with `sudo launchctl kickstart -k system/org.nixos.nix-daemon`.
