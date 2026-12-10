# Qwen Comfy workflows
<!-- created: 2026-12-09T23:42:00-08:00 -->
<!-- updated: 2026-12-10T00:10:00-08:00 — ComfyUI ≥0.48 required for 2.1 VAE -->

| File | Base | LoRA | Use |
|---|---|---|---|
| `qwen-image_rekha_1996_lora_{ui,api}.json` | **2512** | `rekha_1996_qwen2512_fal` | Legacy fal — keep for A/B only |
| `qwen-image21_rekha_1996_s1000_{ui,api}.json` | **Qwen-Image 2.1** | `06_…_s1000` | **Current** Ostris Flux-parity keep <!-- 2026-12-09T23:43:00-08:00 --> |

## 2.1 stack (required on pod)
<!-- 2026-12-09T23:42:00-08:00 -->
<!-- updated: 2026-12-10T00:10:00-08:00 -->

From `Comfy-Org/Qwen-Image-2.1`:

| Slot | File |
|---|---|
| DiT | `split_files/diffusion_models/qwen_image_2.1_int8_convrot.safetensors` (or `_bf16`) |
| TE | `split_files/text_encoders/qwen3vl_8b_int8_convrot.safetensors` |
| VAE | `split_files/vae/qwen_image_2.1_vae_bf16.safetensors` — **not** old `qwen_image_vae` |
| LoRA | `06_qwen-image-21_rekha_1996_v2_fluxparity_s1000.safetensors` · strength_clip **0** |

**ComfyUI:** need **≥ 0.48** (Qwen Image 2.1 VAE detect). On `0.36.0`, VAELoader misdetects as Wan 2.2 → `size mismatch … WanVAE` (`[96,4,…]` vs `[160,12,…]`). Template `uqfngtcno5` `boot_pre.sh` upgrades when the detector is missing. <!-- 2026-12-10T00:10:00-08:00 -->

Do **not** load 2512 DiT / `qwen_2.5_vl_7b` / fal LoRA with the s1000 weight.
