# Qwen Comfy workflows
<!-- created: 2026-12-09T23:42:00-08:00 -->
<!-- updated: 2026-12-10T00:22:00-08:00 — calm prompts, s1000 vs final A/B, speed tips -->

| File | Base | LoRA | Use |
|---|---|---|---|
| `qwen-image_rekha_1996_lora_{ui,api}.json` | **2512** | `rekha_1996_qwen2512_fal` | Legacy fal — A/B only |
| `qwen-image21_rekha_1996_s1000_{ui,api}.json` | **Qwen-Image 2.1** | `06_…_s1000` | Preferred by loss/ID (~1k) |
| `qwen-image21_rekha_1996_s1200_{ui,api}.json` | **Qwen-Image 2.1** | `06_…_final` (s1200) | Final ckpt A/B vs s1000 <!-- 2026-12-10T00:22:00-08:00 --> |

## 2.1 stack (required on pod)
<!-- 2026-12-09T23:42:00-08:00 -->
<!-- updated: 2026-12-10T00:22:00-08:00 -->

From `Comfy-Org/Qwen-Image-2.1`:

| Slot | File |
|---|---|
| DiT | `split_files/diffusion_models/qwen_image_2.1_int8_convrot.safetensors` (or `_bf16`) |
| TE | `split_files/text_encoders/qwen3vl_8b_int8_convrot.safetensors` |
| VAE | `split_files/vae/qwen_image_2.1_vae_bf16.safetensors` — **not** old `qwen_image_vae` |
| LoRA | `06_…_s1000` / `06_…_final` · strength_clip **0** |

**ComfyUI:** need **≥ 0.48** (Qwen Image 2.1 VAE detect). On `0.36.0`, VAELoader misdetects as Wan 2.2 → `size mismatch … WanVAE`. Template `uqfngtcno5` `boot_pre.sh` upgrades when the detector is missing. <!-- 2026-12-10T00:10:00-08:00 -->

Do **not** load 2512 DiT / `qwen_2.5_vl_7b` / fal LoRA with the s1000 weight.

## Prompting (Qwen is intensifier-sensitive)
<!-- created: 2026-12-10T00:22:00-08:00 -->

Avoid stacking **very / very very / extremely**. Prefer one clear adjective:

| Prefer | Avoid |
|---|---|
| tall woman | very very tall towering body frame |
| fair skin | very fair skin |
| wide hips | very wide hips |
| short below-average height man | very very short height below average |

Same seed + same calm prompt → swap only the LoRA node to compare s1000 vs final.

## Speed
<!-- created: 2026-12-10T00:22:00-08:00 -->
<!-- updated: 2026-12-10T00:32:00-08:00 — official cfg1/euler + Turbo 8-step -->

Qwen 2.1 is heavier than Flux fp8 — ~55–60s/gen at cfg 3.5 / `res_multistep` / 16–28 on L40S is expected (~5× Flux).

| Path | Settings | Expect |
|---|---|---|
| **Fast (use this)** | `euler` · `simple` · **cfg 1** · **8 steps** + Turbo LoRA | ~10–20s class |
| Draft | same, 768² | faster still |
| Quality ID | `euler` · cfg 1 · 20–25 · **no** Turbo | slower, better face |

- Official Qwen path is **cfg 1** (skips negative — free 2×). Your cfg 3.5–4 was paying for a useless neg pass.
- Prefer `euler` over `res_multistep`.
- Turbo file: `qwen_image_2.1_turbo_lora_avg_rank_178_bf16.safetensors` (on Comfy + `/mnt/loras`). Stack **after** Rekha LoRA via `LoraLoaderModelOnly`. Fast graph: `qwen-image21_rekha_1996_s1000_fast_api.json`.
- `strength_clip` **0**. Turbo can soften ID — if face drifts, drop Turbo and keep cfg1/euler/16.
