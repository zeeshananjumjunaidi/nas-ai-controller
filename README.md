# nas-ai-controller

Claude Code running in Docker on the UGREEN DXP2800 (192.168.1.40).

The model runs on Anthropic's servers, so the NAS only runs the terminal client. It is light on CPU and RAM. Video renders use the NAS CPU (no GPU), so they are slower than on the PC.

## Files

| File | What it does |
|---|---|
| `docker-compose.yml` | The container, with ffmpeg, Chromium and Python for video work. |
| `claude.sh` | Opens or reattaches a Claude session over SSH. |
| `remote.sh` | Starts Remote Control, so you can drive the NAS Claude from your phone or browser. |
| `setup/init-media-studio.sh` | Makes the video folders on the NAS share. |
| `setup/CLAUDE.md` | Rules Claude follows in the `media-studio` repo. |
| `setup/upload-template.md` | The `upload.md` template for each finished video. |

## Layout on the NAS

| In the container | On the NAS | What |
|---|---|---|
| `/workspace` | `<project folder>/workspace` | Git repos (`nas-ai-controller`, `media-studio`) |
| `/videos` | `/volume1/YouTube` (`\\192.168.1.40\YouTube`) | Finished videos, not in git |
| `/home/node` | Docker volume `claude-home` | Claude login, SSH key, git config |

## Deploy or update (UGOS web UI)

1. Open http://192.168.1.40:9999 and go to **Docker > Project**.
2. Create or edit the project `claude-code`.
3. Paste `docker-compose.yml` and click **Deploy**.
4. Wait for `claude-code ready` in the container log.

Before the first deploy with `/videos`, create a shared folder called `YouTube` in UGOS.

## Get into the container

```
ssh zeeshan@192.168.1.40
sudo docker exec -it -u node claude-code bash
```

On the NAS host there is no `/workspace`. It only exists inside the container.

## GitHub (done 2026-11-29)

The container has its own SSH key, `claude-nas`, added to the GitHub account. It can push to every repo on the account.

To set it up again (for example after deleting the `claude-home` volume):

```
git config --global user.name "Zeeshan Anjum Junaidi"
git config --global user.email "17067044+zeeshananjumjunaidi@users.noreply.github.com"
git config --global init.defaultBranch main
git config --global pull.rebase true
git config --global push.autoSetupRemote true
mkdir -p ~/.ssh && chmod 700 ~/.ssh
ssh-keygen -t ed25519 -C "claude-nas" -f ~/.ssh/id_ed25519 -N ""
ssh-keyscan -t ed25519 github.com >> ~/.ssh/known_hosts
cat ~/.ssh/id_ed25519.pub     # add at github.com/settings/ssh/new
ssh -T git@github.com
```

If the NAS is compromised, delete the `claude-nas` key at github.com/settings/keys.

## First login to Claude

Inside the container, type `claude` and follow the login link. The login is saved in `claude-home`.

## Daily use

- Copy `claude.sh` to the NAS, then run `sudo sh claude.sh` (or `sudo sh claude.sh game-dev` for a named session).
- Detach and leave it running: `Ctrl+b` then `d`.
- Reattach with the same command.

## Remote Control (phone, tablet or browser)

1. Run `sudo sh remote.sh` on the NAS.
2. The first time, answer `y` to trust the folder and to enable Remote Control.
3. Press space to show a QR code, or open the session in the Claude app or claude.ai/code.
4. Press `Ctrl+b` then `d` to detach. It keeps running.

All the work runs on the NAS. Run `sudo sh remote.sh` again after the NAS restarts.

## Remote SSH access

Install Tailscale on the NAS (App Center) and on your devices. Do not port-forward SSH to the internet.

## Safety

- Only `/workspace` and `/videos` are mounted. Claude cannot see your photos, movies or Vaultwarden data.
- To mount another share read-only, add it under `volumes:` with `:ro` at the end.
- Never commit a real `CLAUDE_CODE_OAUTH_TOKEN`.

## Reset

Delete the project and the `claude-code_claude-home` volume in UGOS Docker. This logs Claude out and deletes the GitHub key.
