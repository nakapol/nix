# Secrets inventory

Names and recovery recipes only — **never values**. If a key below is lost
along with its `.age` file, follow the recipe to mint a fresh one.

Key backups: your SSH key (`~/.ssh/id_ed25519`) and the NAS host keys
(`/etc/ssh/ssh_host_*`) are the only decryptors. Lose both and everything
below must be recreated from scratch using this file.

## `aneekl-password.age`

| Key (file content) | Used by | Recreate |
|---|---|---|
| bcrypt hash (single value) | `aneekl` login (`modules/users.nix`) | `mkpasswd -m bcrypt`, then `agenix -e aneekl-password.age`, rebuild NAS |

## `proxy.env.age`

Consumed via `environmentFiles` by `caddy`, `pocket-id`, `tinyauth`
(`containers/proxy.nix`).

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
`containers/misc.nix` (actual, bytestash, it-tools, mazanoke,
release-bot, vaultwarden). File currently contains empty values —
dead entries should be deleted on the next rekey.

| Key | Used by | Recreate |
|---|---|---|
| `VAULT_ADMIN_TOKEN` | Vaultwarden admin panel | `openssl rand -base64 48`. NOTE: container also sets inline `ADMIN_TOKEN=""` — check env precedence when rotating |
| `BYTE_JWT` | Bytestash `JWT_SECRET` (currently empty!) | `openssl rand -base64 48`, then set real auth up |
| `RELEASE_TG_TOKEN` / `RELEASE_TG_CHAT` | release-bot Telegram config (currently empty) | @BotFather for token; chat ID via `getUpdates` |

## Rekey cheat sheet

```sh
cd secrets
agenix -e <file>.age        # rotate a value ($EDITOR, re-encrypts on save)
agenix -r                   # after editing agenix-rules.nix (new recipients)
agenix -c                   # check recipients vs rules
git commit && git push
nixos-rebuild switch --flake .#tnas423 --target-host aneekl@192.168.1.16 --use-remote-sudo
systemctl restart podman-<name>   # containers keep old env until restarted
```
