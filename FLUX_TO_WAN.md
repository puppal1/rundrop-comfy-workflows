# Flux → Wan handoff (no mega-WF)
<!-- created: 2026-12-06T09:45:00-08:00 -->
<!-- updated: 2026-12-06T09:45:00-08:00 -->

Prefer **directory convention + docs**, not one complex pipeline graph.

## Convention
<!-- created: 2026-12-06T09:45:00-08:00 -->

| Step | Where |
|---|---|
| 1. Flux still | Run `flux-simple-dev11.json` (or `…-4Lora.json`) |
| 2. Save / note path | Comfy output, typically under `/workspace/ComfyUI/output/` (or File Browser) |
| 3. Optional staging | Copy favorite stills to `/workspace/flux_stills/` (create once) |
| 4. Wan I2V | Open SVI WF → **Load Image** start frame → pick that still |
| 5. Duration | Set `chunk_size` per [`DURATION.md`](DURATION.md) |
| 6. Motion | Soft prompts; stock LoRAs per [`LORA_NOTES.md`](LORA_NOTES.md) |

## Why not one giant WF
<!-- created: 2026-12-06T09:45:00-08:00 -->

Users struggle to debug Flux + SVI + LoRAs in one graph. Two clear steps keep failures isolatable (Flux bad still vs Wan motion).

Optional later: a LoadImage default path aimed at `/workspace/flux_stills/` — still not a fused pipeline.
