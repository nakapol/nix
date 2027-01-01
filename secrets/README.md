# Secrets inventory

Names and recovery recipes only — **never values**. If a key below is lost
along with its `.age` file, follow the recipe to mint a fresh one.

Key backups: current secrets are encrypted to both the old Ed25519 keys
(`~/.ssh/id_ed25519`, `/etc/ssh/ssh_host_ed25519_key`) and the new RSA-4096
keys (`~/.ssh/aneekl_agenix_rsa`, `/etc/ssh/ssh_host_rsa_key`). Lose all
decryptors and everything below must be recreated from scratch using this
file.

## `aneekl-password.age`

| Key (file content) | Used by | Recreate |
|---|---|---|
| bcrypt hash (single value) | `aneekl` login (`hosts/nixos/amaterasu/users.nix`) | `mkpasswd -m bcrypt`, then `agenix -e aneekl-password.age`, rebuild NAS |

## `proxy.env.age`

Consumed via `environmentFiles` by `caddy`, `pocket-id`, `tinyauth`
(`hosts/nixos/amaterasu/containers/proxy.nix`).

| Key | Used by | Recreate |
|---|---|---|
| `CF_TOKEN` | Caddy Cloudflare DNS-01 (`acme_dns cloudflare`) | dash.cloudflare.com → API Tokens, Zone DNS:Edit |
| `DESEC_KEY` | Unclear — nothing references deSEC now; verify, delete if dead | deSEC token management (or drop the key) |
| `ENCRYPTION_KEY` | Pocket-ID app key | `openssl rand -base64 48` (rotating logs out all sessions) |
| `TINYAUTH_OAUTH_PROVIDERS_POCKETID_CLIENTSECRET` | tinyauth OIDC client | Pocket-ID UI → rotate client secret, update here in the same change |
| `TINY_SECRET` | tinyauth session crypto | `openssl rand -hex 32` (rotating logs everyone out) |
| `TINY_USER` | tinyauth users (`user:bcrypt-hash,...`) | `mkpasswd -m bcrypt` per user, keep `name:hash` format |

Dropped as non-secrets (Dec 2026): `DOMAIN_MAIN` (unused anywhere),
`PUID`/`PGID` (caddy + tinyauth ignore them; pocket-id keeps its own
inline `1000`).

## `misc.env.age`

Consumed via `environmentFiles` by every container in
`hosts/nixos/amaterasu/containers/misc.nix` (actual, bytestash, it-tools,
mazanoke, release-bot, vaultwarden).

| Key | Used by | Recreate |
|---|---|---|
| `VAULT_ADMIN_TOKEN` | Vaultwarden admin panel | `openssl rand -base64 48`. NOTE: container also sets inline `ADMIN_TOKEN=""` — check env precedence when rotating |
| `BYTE_JWT` | Bytestash `JWT_SECRET` | `openssl rand -base64 48` |
| `RELEASE_TG_TOKEN` / `RELEASE_TG_CHAT` | release-bot Telegram config | @BotFather for token; chat ID via `getUpdates` |

## Rekey cheat sheet

```sh
cd secrets   # relative to the repo root
agenix -e <file>.age -i ~/.ssh/aneekl_agenix_rsa   # rotate a value ($EDITOR)
agenix -r -i ~/.ssh/id_ed25519                     # transitional rekey while old recipients remain
agenix -r -i ~/.ssh/aneekl_agenix_rsa              # rekey after Ed25519 removal
agenix -c                                          # check recipients vs rules
git commit && git push
nixos-rebuild switch --flake .#amaterasu --target-host aneekl@amaterasu-deploy --build-host aneekl@amaterasu-deploy --elevate=sudo --ask-elevate-password
systemctl restart podman-<name>   # containers keep old env until restarted
```
