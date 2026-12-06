# Third-party / provenance
<!-- created: 2026-12-06T09:45:00-08:00 -->
<!-- updated: 2026-12-06T09:45:00-08:00 -->

This Runpod pack is a **deploy + ops kit**, not a claim of authorship over upstream Comfy/Wan/Flux stacks.

| Component | Source | Our changes |
|---|---|---|
| Container image | `ls250824/run-comfyui-wan2` (jalberty2018 line) | Template env, ports, cred seed, sidecar, docs |
| Wan / SVI / wrapper graphs | Community SVI / WanVideo ecosystems | **Prompt-blanked**, wired to template `WORKFLOW*` URLs |
| Flux simple graphs | Community Flux Dev Comfy patterns | Prompt-blank / LoRA slot variants |
| Models / LoRAs | Hugging Face repos listed in template env | Auto-download via image provisioning |
| Hub `handler.py` | This repo | Smoke ping only |

Licenses remain with each upstream project. Use Hub/template listing as **packaging + documentation + operator UX** (creds, health, duration/LoRA notes).
