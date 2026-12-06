# Duration presets (SVI)
<!-- created: 2026-12-06T09:45:00-08:00 -->
<!-- updated: 2026-12-06T09:45:00-08:00 -->

Wan SVI length is **not** a single “seconds” widget. You set **chunk size** (frames) and/or **motion latent count** (how many continuation chunks).

Assume **16 fps** and Wan’s `4n+1` frame rule:

`frames ≈ round(seconds × 16 / 4) × 4 + 1`

| Target | Suggested `chunk_size` (frames) | Approx length @16fps | `motion_latent_count` |
|---|---|---|---|
| **5s** | **81** (default in our WFs) | ~5.1s | **1** (single chunk) |
| **10s** | **161** | ~10.1s | 1 — or keep 81 and raise motion count (see below) |
| **15s** | **241** | ~15.1s | 1 |
| **20s** | **321** | ~20.1s | 1 |
| **30s** (optional stress) | **481** | ~30.1s | 1 — VRAM/time up; soft-ID drift risk |
| **~60s** | not a default smoke | use multi-chunk / long-video path | advanced only |

## Where to edit in Comfy
<!-- created: 2026-12-06T09:45:00-08:00 -->

In SVI WFs (`WAN22-i2v-SVI-20-pro_5s*.json`, `…-pod.json`):

1. Node titled **Chunk size** (`chunk_size`) — set to the frames column above.
2. Node titled **Motion Latent Count** (`motion_latent_count`) — keep **1** for a single long chunk; raise only if your graph is built for multi-chunk continue (Power-Flow chunk list).

**Which WF file**

| Use | File |
|---|---|
| Short / smoke 5s | `WAN22-i2v-SVI-20-pro_5s.json` or `…_5s_lightx2v_motion_fix.json` |
| Longer / full pod graph | `WAN22-i2v-SVI-20-pro-pod.json` or wrapper `WAN22-wrapper-i2v-SVI-20-pro-pod.json` |

## Env hint (operators / agents)
<!-- created: 2026-12-06T09:45:00-08:00 -->

Optional: set `CLIP_SECONDS=5|10|15|20|30` on the Pod as a **reminder** — this template does not auto-patch WF JSON yet. Match the table by hand (or future script).

Grok native one-shot ceiling is **~15s**; longer Grok uses extensions. Our **5–20** defaults align better with both SVI smokes and that world; **30** is optional stress.
