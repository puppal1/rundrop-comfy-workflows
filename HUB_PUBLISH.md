# Hub publish — WAN22 SVI + Flux (operator pack)
<!-- created: 2026-12-06T09:35:00-08:00 -->
<!-- updated: 2026-12-06T09:41:00-08:00 -->

Goal: list this workflow repo on https://console.runpod.io/hub alongside the Pod template **`50qjva6kfr`**.

## Already in repo
<!-- created: 2026-12-06T09:41:00-08:00 -->

| Path | Role |
|---|---|
| `handler.py` | Hub smoke (ping → 200) |
| `.runpod/hub.json` | Listing; `endpointType: LB` so Pod deploy is offered |
| `.runpod/tests.json` | `svi_flux_ping` |
| `.runpod/Dockerfile` | Slim Hub build/test image |
| `.runpod/README.md` | Hub-facing blurb + **admin / wamu** creds |
| `CONNECT.md` | Connect cheat-sheet (ports / creds) |
| `DURATION.md` | 5/10/15/20 (+ optional 30) duration notes |
| `LORA_NOTES.md` | LoRA paths / optional `/mnt` linker |
| `FLUX_TO_WAN.md` | Docs path Flux → Wan (no mega WF) |
| `THIRD_PARTY.md` | Provenance for community WFs |
| `pod/boot_pre.sh` | HF_TOKEN fail-loud + curl pack panel |
| `pod/sidecar.py` | Thin stdlib **:8675** (`/` `/healthz` `/api/connect`) |

Production Pod template: `50qjva6kfr` · image `ls250824/run-comfyui-wan2:19092026` · ports include **8675/http** · boot runs `boot_pre.sh` then `exec /start.sh`.

Release tag for this pack: **`v0.2.3-pack`** (Hub indexes releases, not bare commits).
<!-- updated: 2026-12-06T10:05:00-08:00 — v0.2.3-pack Hub test GPU/CUDA fix -->

## Console steps
<!-- created: 2026-12-06T09:35:00-08:00 -->

1. https://console.runpod.io/hub → **Add your repo** → **Get Started**
2. Paste: `https://github.com/puppal1/rundrop-comfy-workflows`
3. Confirm `.runpod/*` + GitHub release **`v0.2.0-pack`** are detected
4. Wait **Pending** → Runpod review → live
5. Deploy as **Pod** → Comfy `admin` / `wamu` · Pack panel `:8675`

## Notes
<!-- created: 2026-12-06T09:41:00-08:00 -->

- Hub indexes **releases**, not bare commits.
- Smoke handler does not run Comfy; full gens need the Pod image + model auto-pull.
- Pack panel is **not** wamuStudio (train Hub is `rundrop-musubi-wan22-i2v`).
- `boot_pre.sh` exits 1 if `HF_TOKEN` empty — keep `{{ RUNPOD_SECRET_HF_TOKEN }}` on the template.
