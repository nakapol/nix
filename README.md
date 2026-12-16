# nixos-config

Declarative machines: NixOS NAS + nix-darwin Mac, one flake, one `nixpkgs`.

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

## Mac layout

- `hosts/apollon/` — Darwin host: system config, user home, Homebrew bridge
- `modules/darwin.nix` — shared macOS bits (nix settings, GC, nix-managed brews)
- `modules/devtools.nix` — CLI package list (ported from `brew leaves`)

Homebrew remains only as a declarative backend (casks + 3 formulae
with no nixpkgs equivalent: `musl-cross`, `mole`, `pi-coding-agent`).
Phase B (later): replace the remaining casks natively, then run brew's
`uninstall.sh` and drop the `homebrew` block.

## Homebrew rules

- Casks are nix-declared (`homebrew.casks`); never `brew install` one by
  hand — `cleanup = "uninstall"` deletes it on the next rebuild.
- Upgrade with `brew upgrade --formula` only. Bare `brew upgrade`
  also bumps casks out from under nix — let casks update via rebuild
  or their own self-updaters instead.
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
