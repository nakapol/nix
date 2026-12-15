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
  --target-host aneekl@192.168.1.16 --use-remote-sudo
```

Activation needs root on the NAS: nixos-rebuild SSHes in as `aneekl`
(wheel) and elevates with remote sudo. Passwordless sudo for wheel is
required (`security.sudo.wheelNeedsPassword = false`), since the SSH
session has no TTY for a password prompt.

Rebuilding from the M1 Mac? Add `--build-host aneekl@192.168.1.16` so
the NAS compiles its own x86_64 closure instead of the Mac.

## Mac layout

- `hosts/knotbook/` — Darwin host: system config, user home, Homebrew bridge
- `modules/darwin.nix` — shared macOS bits (nix settings, GC, nix-managed brews)
- `modules/devtools.nix` — CLI package list (ported from `brew leaves`)

Homebrew remains only as a declarative backend (casks + 3 formulae
with no nixpkgs equivalent: `musl-cross`, `mole`, `pi-coding-agent`).
Phase B (later): replace the remaining casks natively, then run brew's
`uninstall.sh` and drop the `homebrew` block.
