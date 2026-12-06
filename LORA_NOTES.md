# Stock LoRA optimization notes (not ID LoRAs)
<!-- created: 2026-12-06T09:45:00-08:00 -->
<!-- updated: 2026-12-06T09:45:00-08:00 -->

These ship via template env on `50qjva6kfr`. **Do not** treat character/ID LoRAs here — train those separately (wamuStudio / musubi).

| File (template pull) | Role | When to use |
|---|---|---|
| `wan2.2_i2v_A14b_*_lora_rank64_lightx2v_4step_1022` high/low | Distill **4-step** speed | Fast smokes, draft motion; less nuance |
| `Wan_2_2_I2V_A14B_HIGH_lightx2v_4step_lora_v1030_rank_64_bf16` | Alt 4-step high | Same family; prefer one 4-step pair, don’t stack duplicates |
| `SVI_v2_PRO_*_HIGH/LOW_lora_rank_128` | **SVI Pro** long/chunk glue | SVI graphs, multi-chunk / longer clips |
| `wan2.2_i2v_lightx2v_motion_fix_*` high/low | Soft / slow motion bias | Soft portrait hold, blink/breath smokes; pair with soft prompts |

## Practical combos
<!-- created: 2026-12-06T09:45:00-08:00 -->

| Goal | Prefer |
|---|---|
| Quick 5s draft | lightx2v **4-step** high+low |
| Soft ID-safe hold | **motion_fix** high+low (± light SVI Pro if graph expects it) |
| Longer 15–20s SVI | **SVI Pro** high+low; raise `chunk_size` per `DURATION.md` |
| Max quality slow | Full steps, SVI Pro; drop 4-step distill |

**Avoid:** stacking every LoRA at once; mixing two different 4-step variants; cranking motion_fix + wild dance prompts (fights the LoRA).
