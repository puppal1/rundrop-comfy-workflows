# Qwen-Image 2.1 — next plan (Rekha)
<!-- created: 2026-12-10T00:40:00-08:00 -->
<!-- updated: 2026-12-10T10:03:00-08:00 — HOLD Edit 2511; push Heretic + 2.1 -->

Instruction-following is strong; ID + duals + speed + NS are the gaps.

**Priority (user 2026-12-10):** ship **Heretic TE + Image 2.1** (T2I/NSF + rekha LoRA). **HOLD Edit 2511** train/infer for now. <!-- 2026-12-10T10:03:00-08:00 -->

## 1. Train better (ID)
<!-- 2026-12-10T00:40:00-08:00 -->

Keep Flux-parity rails (`lr 5e-4`, DG@3, rank 16, UNet-only, `cache_te`, convrot8). Change **data + captions**, not knobs first.

| Change | Why |
|---|---|
| More **waist-up / face-clear** keepers (≥40% of set) | Duals starve face; train must over-weight face |
| Cap **dual** share ≤15–20% until singles ID ≥4/6 | Current dual gens steal capacity |
| Captions: **no** `very/very very` | Qwen overweight intensifiers; train samples had them |
| Caption template: `trigger, age band, 1 face trait, 1 hair, 1 body, outfit, framing, light` | Match infer style |
| Sample prompts in Ostris: calm (same template) | Align train probe with prod |
| Keep **s1000** as default export; still save final for A/B | Loss preferred ~1k |
| Next run: **+200–400 steps** only if face set grows | Don’t just re-run same 100 pairs |
| Infer always `strength_clip=0` | TE not trained |

Optional later: rank 32 on face-heavy set if rank16 plateaus.

## 2. Ideal prompts
<!-- 2026-12-10T00:40:00-08:00 -->

Qwen follows literally — write like a shot list, not Flux purple prose.

**Order (T2I):**
1. `rekha_1996`
2. age / face (one short clause)
3. framing (`waist-up` | `full-body head-to-toe`)
4. outfit (concrete colors)
5. other person (short, last)
6. light + camera
7. `no bindi, no sindoor`

**Rules:** one intensifier max per trait · no stacked height words · dual = Rekha first, man as short tail · prefer `cfg 1` (neg ignored) unless you need cfg~2 for text/signage.

**ID gate:** waist-up alone must lock before any dual. Same seed A/B s1000 vs final.

## 3. Speed / optimization (no Turbo on duals)
<!-- 2026-12-10T00:40:00-08:00 -->

Turbo 8-step **fails** duals/intimacy (melted limbs, multi-face). Keep it for **single waist-up drafts only**.

| Lever | Setting | Gain |
|---|---|---|
| Sampler | `euler` + `simple` | vs `res_multistep` |
| CFG | **1** | skips neg ≈ free 2× |
| Steps | 16–20 quality · 8+Turbo **singles only** | |
| Res | draft **768²** → keeper 1024² | |
| Stack | Rekha LoRA only on duals (no Turbo) | quality |
| Pod | Comfy ≥0.48 · int8 convrot DiT (already) | |
| Later | enable `comfy_kitchen` CUDA (currently disabled) · torch **cu130** | kernel path |

Target dual quality path: **~25–40s** on L40S (not Flux 10s). Accept that or draft@768.

## 4. NS / uncensored stack + WFs
<!-- 2026-12-10T00:40:00-08:00 -->

Censorship is mostly the **stock TE**, not the DiT. On current pod (`uqfngtcno5`):

| Slot | Stock (now) | NS swap |
|---|---|---|
| TE | `qwen3vl_8b_int8_convrot` | **Heretic** `qwen3vl_8b_w4a8_heretic.safetensors` ([pottokao](https://huggingface.co/pottokao/Qwen-Image-2.1-Text-Encoder-Heretic-W4A8)) via `CLIPLoader` type `qwen_image` |
| DiT | int8 convrot (fine) | optional UC GGUF `qwen-image-2.1-UC-Q4_K_M.gguf` ([Decomfy](https://decomfy.com/qwen-image-2-1-uncensored-comfyui/)) |
| VAE | `qwen_image_2.1_vae_bf16` | same |

**Ready WFs (download):**
- [Abiray GGUF T2I](https://huggingface.co/Abiray/Qwen-Image-2.1-GGUF/blob/main/Qwen_Image_2.1_GGUF_Text2Image.json)
- [Abiray GGUF I2I/Edit](https://huggingface.co/Abiray/Qwen-Image-2.1-GGUF/blob/main/Qwen_Image_2.1_GGUF_Image2Image_Edit.json)
- Guides: [HoangYell](https://hoangyell.com/qwen-image-2-1-uncensored-comfyui/) · [Decomfy](https://decomfy.com/qwen-image-2-1-uncensored-comfyui/) · Rozenlaan heretic templates

**Minimal NS upgrade on this pod:** pull Heretic TE only (~6 GB) → swap CLIP node → keep Rekha LoRA + VAE. Nodes: stock loaders OK for W4A8 safetensors; GGUF path needs `ComfyUI-GGUF` (+ Qwen3VL-TE patch if GGUF TE).

## Suggested order
<!-- 2026-12-10T00:40:00-08:00 -->
<!-- updated: 2026-12-10T10:03:00-08:00 -->

1. **Heretic TE** on Comfy pod + `/mnt` (NS unlock) — use `nsfw/qwen21_nsf_*_heretic_*.json`
2. Finish / A/B **2.1** rekha LoRA (s600 interim · s1000/final when ready) — cfg1/euler · strength_clip **0**
3. Lock **PROMPT_CARD** T2I + numeric dims; dual WF no Turbo
4. **HOLD** Edit-2511 Ostris jobs (`…_edit2511-rekha-id/body`) until Heretic+2.1 path is solid
5. Later: face-heavy recaption → new 2.1 Ostris; then revisit Edit 2511
