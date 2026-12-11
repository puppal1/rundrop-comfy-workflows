# Hub publish — rundrop Comfy pack (Qwen 2.1 + Wan SVI)
<!-- created: 2026-12-06T09:35:00-08:00 -->
<!-- updated: 2026-12-10T16:46:00-08:00 — active template uqfngtcno5 · disk 150 GB -->

Goal: keep https://github.com/puppal1/rundrop-comfy-workflows in sync with Pod template **`uqfngtcno5`**.

**Living git steps:** `../GIT_RECIPE.md` (sibling of `_hub_repo`).

## Already in repo
<!-- created: 2026-12-06T09:41:00-08:00 -->
<!-- updated: 2026-12-10T16:46:00-08:00 -->

| Path | Role |
|---|---|
| `handler.py` | Hub smoke (ping → 200) |
| `.runpod/*` | Hub listing + tests |
| `CONNECT.md` | Ports / creds |
| `pod/boot_pre.sh` | HF fail-loud + Comfy ≥0.48 path + pack panel |
| `pod/sidecar.py` | `:8675` health |
| `TEMPLATE_uqfngtcno5.md` | Operator card — **disk 150 GB**, Qwen-first, no Flux |
| `workflows/qwen/heretic/` | Active Heretic T2I / I2I WFs |

| | |
|---|---|
| Production Pod template | **`uqfngtcno5`** |
| Image | `ls250824/run-comfyui-wan2:19092026` |
| Container disk | **150 GB** (do not bump) |
| Mounts | none |
| Creds | Comfy `admin` / `wamu` |

## Console (Hub listing only)
<!-- created: 2026-12-06T09:35:00-08:00 -->

1. https://console.runpod.io/hub → repo `puppal1/rundrop-comfy-workflows`
2. Hub indexes **releases**; Pods curl **`main`** for `boot_pre.sh` / WF raw URLs
3. Deploy Pod from template **`uqfngtcno5`** → 150 GB

## Notes
<!-- created: 2026-12-06T09:41:00-08:00 -->
<!-- updated: 2026-12-10T16:46:00-08:00 -->

- Prefer **not** PATCHing template env/args unless required — Storage path can flip to `/workspace`.
- `50qjva6kfr` deleted; do not revive.
