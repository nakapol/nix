# Fleet commands: build on the target, orchestrate from here (apollon).
# See https://parkerjones.dev/posts/nix-fleet-one-flake/

# Deploy to this Mac (apollon)
deploy-apollon:
    sudo darwin-rebuild switch --flake .#apollon

# Deploy to the NAS (amaterasu). Default is remote (from this Mac): the
# Mac can't compile an x86_64-linux closure, so --build-host hands the
# build to the NAS itself. Use `just deploy-amaterasu local` when run
# inside a repo checkout ON the NAS.
deploy-amaterasu mode='remote':
    @if [ '{{mode}}' = 'local' ]; then sudo nixos-rebuild switch --flake .#amaterasu; else nix run nixpkgs#nixos-rebuild -- switch --flake .#amaterasu --target-host aneekl@amaterasu-deploy --build-host aneekl@amaterasu-deploy --elevate=sudo --ask-elevate-password; fi

# Type-check amaterasu without building anything
check-amaterasu:
    nix eval --raw .#nixosConfigurations.amaterasu.config.system.build.toplevel.drvPath

# Type-check apollon without building anything
check-apollon:
    nix eval --raw .#darwinConfigurations.apollon.system.drvPath

# Format nix files (containers/ excluded: compose2nix output)
fmt:
    nix run .#formatter.aarch64-darwin -- $(git ls-files '*.nix' | grep -v '/containers/')
