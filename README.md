# nixos-config

Declarative machines: NixOS NAS + nix-darwin Mac, one flake, one `nixpkgs`.

## Rebuild

Mac (`knotbook`, M1):

```sh
sudo darwin-rebuild switch --flake .#knotbook
```

NAS (`tnas423`, run from anywhere with SSH access):

```sh
nixos-rebuild switch --flake .#tnas423 \
  --target-host aneekl@192.168.1.16 --elevate=sudo
```

Activation needs root on the NAS: nixos-rebuild SSHes in as `aneekl`
(wheel) and elevates with remote sudo. Passwordless sudo for wheel is
required (`security.sudo.wheelNeedsPassword = false`), since the SSH
session has no TTY for a password prompt.

Rebuilding from the M1 Mac? Add `--build-host aneekl@192.168.1.16` so
the NAS compiles its own x86_64 closure instead of the Mac.

## Where this repo lives (remotes)

No remote yet (Dec 2026) — the laptop clone is the only copy. Pick one
before wipe-day (see checklist below):

1. **Bare repo on the NAS** (simplest, no third party):
   `git init --bare ~/nixos-config.git` on the NAS, then
   `git remote add nas aneekl@192.168.1.16:~/nixos-config.git`.
   Ciphertext never leaves your machines.
2. **GitHub private repo** — fine as a second push target, but the
   `.age` ciphertext becomes harvestable (accept: tokens are rotatable).
   Never push before the PQ conversion if you go this route.
3. **Tangled knot on the NAS** (later) — self-hosted forge via their
   NixOS module, plain git underneath, NixOS-microVM CI could run
   `nix flake check` per push.

## Pre-wipe checklist (laptop)

Losing this machine without these means locked-out secrets:

- [ ] Back up `~/.ssh/id_ed25519` (only agenix editing key) somewhere safe
- [ ] Back up NAS `/etc/ssh/ssh_host_*` (only activation decryptor)
- [ ] Push the repo somewhere (`nas` remote, bundle on USB, anything)
- [ ] `secrets/README.md` is the recovery manual — it lists every key
  and how to re-mint it

## Mac layout

- `hosts/knotbook/` — Darwin host: system config, user home, Homebrew bridge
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

## Fresh device (knotbook)

Bootstrap: install Nix, then `nix run nix-darwin -- switch --flake .#knotbook`.
After that, plain `darwin-rebuild switch` as usual.

Before the first rebuild:

- [ ] Sign into the App Store (else `mas install` for Bitwarden/wBlock aborts activation)
- [ ] Restore `~/.ssh/id_ed25519` (without it you can't `agenix -e`; NAS deploys still work)
- [ ] Manually reinstall Helium, Crest, Unraid USB Creator (not nix-managed)

Expect to re-log into everything: nix restores machine state (packages,
casks, fonts, shell), not personal state (browser profiles, app sessions,
SSH/GPG keys, OrbStack VMs).
