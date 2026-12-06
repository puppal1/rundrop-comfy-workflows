# Hub publish — WAN22 SVI + Flux
<!-- created: 2026-12-06T09:35:00-08:00 -->
<!-- updated: 2026-12-06T09:35:00-08:00 -->

Goal: list this workflow repo on https://console.runpod.io/hub alongside the Pod template **`50qjva6kfr`**.

## Already in repo
<!-- created: 2026-12-06T09:35:00-08:00 -->

| Path | Role |
|---|---|
| `handler.py` | Hub smoke (ping → 200) |
| `.runpod/hub.json` | Listing; `endpointType: LB` so Pod deploy is offered |
| `.runpod/tests.json` | `svi_flux_ping` |
| `.runpod/Dockerfile` | Slim Hub build/test image |
| `.runpod/README.md` | Hub-facing blurb + **admin / wamu** creds |

Production Pod template (unchanged): `50qjva6kfr` · image `ls250824/run-comfyui-wan2:19092026`.

## Console steps
<!-- created: 2026-12-06T09:35:00-08:00 -->

1. https://console.runpod.io/hub → **Add your repo** → **Get Started**
2. Paste: `https://github.com/puppal1/rundrop-comfy-workflows`
3. Confirm `.runpod/*` + a GitHub **release** are detected
4. Wait **Pending** → Runpod review → live
5. Deploy as **Pod** → Comfy `admin` / `wamu`

## Notes
<!-- created: 2026-12-06T09:35:00-08:00 -->

- Hub indexes **releases**, not bare commits.
- Smoke handler does not run Comfy; full gens need the Pod image + model auto-pull.
