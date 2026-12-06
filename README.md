# rundrop-comfy-workflows
<!-- created: 2026-12-06T00:42:00-08:00 -->
<!-- updated: 2026-12-06T09:45:00-08:00 — pack docs + :8675 panel -->

Prompt-blank ComfyUI workflows + **operator pack** for Runpod template **`50qjva6kfr`** (Wan SVI + Flux).

**Pod deploy:** https://console.runpod.io/deploy?template=50qjva6kfr  
**Hub:** `.runpod/` + `handler.py` — see [`HUB_PUBLISH.md`](HUB_PUBLISH.md).

## Operator docs
<!-- created: 2026-12-06T09:45:00-08:00 -->

| Doc | What |
|---|---|
| [`CONNECT.md`](CONNECT.md) | Ports + **admin/wamu** cheat-sheet |
| [`DURATION.md`](DURATION.md) | 5 / 10 / 15 / 20 (+ optional 30) via `chunk_size` |
| [`LORA_NOTES.md`](LORA_NOTES.md) | Stock LoRAs — when to use which (not ID LoRAs) |
| [`FLUX_TO_WAN.md`](FLUX_TO_WAN.md) | Flux still → Wan I2V handoff (dir convention) |
| [`THIRD_PARTY.md`](THIRD_PARTY.md) | Provenance / upstream credit |
| `pod/boot_pre.sh` + `pod/sidecar.py` | Boot cheat-sheet, HF_TOKEN fail, **:8675** `/healthz` |

Raw WF URLs: `https://raw.githubusercontent.com/puppal1/rundrop-comfy-workflows/main/<file>.json`

## Notes — passwords (intentional plaintext)
<!-- created: 2026-12-06T09:35:00-08:00 -->
<!-- updated: 2026-12-06T09:45:00-08:00 -->

Connect URLs are `https://<podId>-PORT.proxy.runpod.net` — the **pod id is only known to whoever spun that pod**.

| Port | Service | Username | Password |
|---|---|---|---|
| **8188** | ComfyUI `/login` | `admin` | `wamu` |
| **8888** | JupyterLab | — | `wamu` |
| **9000** | Code-Server | — | `wamu` |
| **8675** | Pack panel | — | open |
