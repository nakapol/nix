# nixos-config

Declarative machines: NixOS NAS + nix-darwin Mac, one flake, one `nixpkgs`.

## Layout

The flake is the one import graph: `flake.nix` lists every module each
machine loads, in order. No nix file imports another. Hosts live under
`hosts/<os>/<name>/`; genuinely shared bits live in `modules/`
(`shared/` for both OSes — currently just `nix.nix`; `nixos/`,
`darwin/` reserved for OS-shared modules as the fleet grows).

```
flake.nix                  the one import graph
hosts/
  nixos/                   NixOS machines
    amaterasu/             the NAS (x86_64-linux)
      configuration.nix    host identity (hostName, stateVersion)
      hardware-configuration.nix   generated, do not hand-edit
      boot.nix             systemd-boot + dual-ESP mirror
      networking.nix       bond0 -> br0, static IP
      sysctl.nix           kernel/network tuning
      core.nix             timezone, zram, base packages, git config
      storage.nix          hd-idle spindown, bcachefs scrub
      graphics.nix         i915 QuickSync / VA-API / OpenCL
      users.nix            aneekl user, SSH, agenix password
      docker.nix           optional docker backend (not enabled in flake)
      containers/          podman stacks (compose2nix), imported by flake
        proxy.nix          caddy, pocket-id, tinyauth
        homeassistant.nix  homeassistant
        misc.nix           actual, bytestash, it-tools, mazanoke, release-bot, vaultwarden
        seedbox.nix        jellyfin, sonarr, radarr, prowlarr, qbittorrent, seerr, byparr, recyclarr
  darwin/                  darwin machines
    apollon/               this Mac (aarch64-darwin)
      configuration.nix    identity, homebrew, home-manager wiring
      darwin.nix           fonts, nix-managed brew formulae
      home.nix             user persona (zsh, shell init)
      devtools.nix         CLI package list (from `brew leaves`) + fenix rust
modules/
  shared/nix.nix           nix settings for both OSes
  nixos/                   (reserved)
  darwin/                  (reserved)
secrets/                   agenix: rules + .age files (fleet-wide:
                           keyed by recipients, used by hosts/nixos/amaterasu)
```

## Rebuild

Mac (`apollon`, M1):

```sh
sudo darwin-rebuild switch --flake .#apollon
```

NAS (`amaterasu`, run from your Mac — `nixos-rebuild` isn't installed on
macOS, so run it from nixpkgs; all real work happens on the NAS):

```sh
nix run nixpkgs#nixos-rebuild -- switch --flake .#amaterasu \
  --target-host aneekl@192.168.1.16 --build-host aneekl@192.168.1.16 \
  --elevate=sudo
```

`--build-host` matters: your Mac can't compile the x86_64 closure, so
the NAS builds its own config and your Mac just orchestrates.

Activation needs root on the NAS: nixos-rebuild SSHes in as `aneekl`
(wheel) and elevates with remote sudo. If the NAS still wants a sudo
password, add `--ask-elevate-password`, or set
`security.sudo.wheelNeedsPassword = false` on the NAS for
passwordless rebuilds (no TTY exists for a prompt otherwise).

## Fleet commands (`justfile`)

The same workflow, packaged: deploy targets build on the target machine
(your Mac can't compile the x86_64 NAS closure, so `--build-host` hands
the build to the NAS) and `check-*` type-checks a whole host config with
`nix eval` — no build. Needs `just` (e.g. `nix run nixpkgs#just`).

```sh
just deploy-apollon       # this Mac
just deploy-amaterasu     # NAS over SSH, builds on the NAS
                          #   (add `local` when run inside a checkout on the NAS)
just check-amaterasu      # near-instant eval, no build
just check-apollon
just fmt                   # alejandra, excludes compose2nix output
```

## Where this repo lives (remotes)

Origin is your Tangled knot (`origin`). The pre-wipe rule still stands:
keep a second copy somewhere you control (bundle on USB is enough) —
a knot you can't reach is a backup you don't have.

Notes that still apply:

- `.age` ciphertext on the knot is harvestable in theory (accepted:
  tokens are rotatable, PQ conversion deferred).
- Before wipe-day, the checklist below still decides whether you
  survive losing the laptop.

## Pre-wipe checklist (laptop)

Losing this machine without these means locked-out secrets:

- [ ] Back up `~/.ssh/id_ed25519` (only agenix editing key) somewhere safe
- [ ] Back up NAS `/etc/ssh/ssh_host_*` (only activation decryptor)
- [ ] Push the repo somewhere (`nas` remote, bundle on USB, anything)
- [ ] `secrets/README.md` is the recovery manual — it lists every key
  and how to re-mint it

## Editing

- Format with the flake formatter: `nix fmt`.
- Secrets: see `secrets/README.md` (agenix).
- `containers/` (under `hosts/nixos/amaterasu/`) is compose2nix-
  generated output, imported by the flake as-is — don't hand-edit the
  service definitions.

## Homebrew rules (apollon)

- Casks are nix-declared (`homebrew.casks`); never `brew install` one by
  hand — `cleanup = "uninstall"` deletes it on the next rebuild.
- Upgrade with `brew upgrade --formula` only. Bare `brew upgrade`
  also bumps casks out from under nix — let casks update via rebuild
  or their own self-updaters instead.
- `node` stays on brew: it's `pi-coding-agent`'s dependency, not a user
  install (your own node is nix's `nodejs_26`).

Homebrew remains only as a declarative backend (casks + 3 formulae
with no nixpkgs equivalent: `musl-cross`, `mole`, `pi-coding-agent`).
Phase B (later): replace the remaining casks natively, then run brew's
`uninstall.sh` and drop the `homebrew` block.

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
