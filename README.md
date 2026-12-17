# nixos-config

Declarative machines: a NixOS NAS (`amaterasu`) and a nix-darwin Mac
(`apollon`), in one flake on one `nixpkgs`. The flake is the one import
graph: every module each machine loads is listed explicitly in
`flake.nix` — no nix file imports another.

## Quick start

```sh
nix run nixpkgs#just -- deploy-apollon       # rebuild this Mac
nix run nixpkgs#just -- deploy-amaterasu     # rebuild the NAS over SSH
```

Prefer installing `just` persistently: `nix profile install nixpkgs#just`,
then drop the `nix run nixpkgs#just --` prefix.

| Command | What it does |
|---|---|
| `just deploy-apollon` | `darwin-rebuild switch` on this Mac |
| `just deploy-amaterasu` | rebuild the NAS over SSH (`local` arg = run inside a checkout **on** the NAS) |
| `just check-amaterasu` / `check-apollon` | type-check a whole host config via `nix eval` — no build, near-instant |
| `just fmt` | alejandra, skips `containers/` (compose2nix output) |

Full command list: `just --list`.

### Rebuild without `just`

Mac:

```sh
sudo darwin-rebuild switch --flake .#apollon
```

NAS (orchestrate from the Mac; `nixos-rebuild` isn't installed on macOS,
so run it from nixpkgs):

```sh
nix run nixpkgs#nixos-rebuild -- switch --flake .#amaterasu \
  --target-host aneekl@192.168.1.16 --build-host aneekl@192.168.1.16 \
  --elevate=sudo
```

`--build-host` matters: your Mac can't compile the x86_64 closure, so the
NAS builds its own config and the Mac only orchestrates. Activation needs
root — nixos-rebuild SSHes in as `aneekl` (wheel) and elevates with
remote sudo. If the NAS still wants a sudo password, add
`--ask-elevate-password`, or set `security.sudo.wheelNeedsPassword = false`
on the NAS for passwordless rebuilds (no TTY exists for a prompt
otherwise). On the NAS itself, the equivalent is
`sudo nixos-rebuild switch --flake .#amaterasu` from a repo checkout.

## Layout

Hosts live under `hosts/<os>/<name>/`; shared bits under `modules/`
(`shared/` for both OSes, `nixos/` and `darwin/` reserved for
OS-level modules as the fleet grows).

```
flake.nix                  the one import graph (every module, bare)
hosts/
  nixos/amaterasu/         the NAS (x86_64-linux)
    configuration.nix      host identity (hostName, stateVersion)
    hardware-configuration.nix   generated, do not hand-edit
    boot.nix               systemd-boot + dual-ESP mirror
    networking.nix         bond0 -> br0, static IP (nftables firewall)
    sysctl.nix             kernel/network tuning
    core.nix               timezone, zram, base packages, git config
    storage.nix            hd-idle spindown, bcachefs scrub
    graphics.nix           i915 QuickSync / VA-API / OpenCL
    users.nix              aneekl user, SSH, agenix password
    docker.nix             optional docker backend (not enabled in flake)
    containers/            podman stacks (compose2nix), imported by flake
      proxy.nix            caddy, pocket-id, tinyauth
      tailscale.nix        tailscale container (subnet router)
      homeassistant.nix    homeassistant
      misc.nix             actual, bytestash, it-tools, mazanoke, release-bot, vaultwarden
      seedbox.nix          jellyfin, sonarr, radarr, prowlarr, qbittorrent, seerr, byparr, recyclarr
  darwin/apollon/          this Mac (aarch64-darwin)
    configuration.nix      identity, homebrew, home-manager wiring
    darwin.nix             fonts, nix-managed brew formulae
    home.nix               user persona (zsh, shell init)
    devtools.nix           CLI package list (from `brew leaves`) + fenix rust
modules/
  shared/nix.nix           nix settings for both OSes
  nixos/                   (reserved)
  darwin/                  (reserved)
secrets/                   agenix rules + .age files — fleet-wide (keyed by
                           recipients), used by hosts/nixos/amaterasu
```

## Editing

- Format: `just fmt` (equivalently
  `nix run .#formatter.aarch64-darwin -- <files>`). Skip `containers/`
  in manual runs — it's compose2nix output.
- `containers/*` are generated service definitions, imported as-is —
  regenerate from compose, don't hand-edit the deployments.
- Secrets: see `secrets/README.md` (agenix) — run `cd secrets && agenix -e`.

## Where this repo lives (remotes)

Origin is your Tangled knot (`origin`). The pre-wipe rule still stands:
keep a second copy somewhere you control (bundle on USB is enough) —
a knot you can't reach is a backup you don't have.

Notes that still apply:

- `.age` ciphertext on the knot is harvestable in theory (accepted:
  tokens are rotatable, PQ conversion deferred).
- Before wipe-day, the checklist below still decides whether you
  survive losing the laptop.

### Pre-wipe checklist (laptop)

Losing this machine without these means locked-out secrets:

- [ ] Back up `~/.ssh/id_ed25519` (only agenix editing key) somewhere safe
- [ ] Back up NAS `/etc/ssh/ssh_host_*` (only activation decryptor)
- [ ] Push the repo somewhere (`nas` remote, bundle on USB, anything)
- [ ] `secrets/README.md` is the recovery manual — it lists every key
  and how to re-mint it.

## Homebrew rules (apollon)

Homebrew is only a declarative backend — casks plus 3 formulae with no
nixpkgs equivalent (`musl-cross`, `mole`, `pi-coding-agent`). Phase B
(later): replace the remaining casks natively, run brew's `uninstall.sh`,
and drop the `homebrew` block.

- Casks are nix-declared (`homebrew.casks`); never `brew install` one by
  hand — `cleanup = "uninstall"` deletes it on the next rebuild.
- Upgrade with `brew upgrade --formula` only. Bare `brew upgrade` also
  bumps casks out from under nix — let casks update via rebuild or their
  own self-updaters instead.
- `node` stays on brew: it's `pi-coding-agent`'s dependency, not a user
  install (your own node is nix's `nodejs_26`).

## Fresh device (apollon)

Bootstrap: install Nix, then `nix run nix-darwin -- switch --flake .#apollon`.
After that, plain `darwin-rebuild switch` as usual.

Before the first rebuild:

- [ ] Sign into the App Store (else `mas install` for Bitwarden/wBlock aborts activation)
- [ ] Restore `~/.ssh/id_ed25519` (without it you can't `agenix -e`; NAS deploys still work)
- [ ] Manually reinstall Helium, Crest, Unraid USB Creator (not nix-managed)

Expect to re-log into everything: nix restores machine state (packages,
casks, fonts, shell), not personal state (browser profiles, app sessions,
SSH/GPG keys, OrbStack VMs).
