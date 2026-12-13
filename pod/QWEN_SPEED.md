# Qwen T2I speed — pod recipe
<!-- created: 2026-12-10T22:03:00-08:00 -->
<!-- updated: 2026-12-13T07:13:00-08:00 — T8 lock line + L40S note -->

Install-only pack for Comfy Qwen 2.1 speed nodes. **WFs stay local** until tested.

## Sampler lock (local Heretic + rekha LoRA)
<!-- created: 2026-12-10T22:03:00-08:00 -->

| Knob | Value |
|---|---|
| Sampler | euler / simple |
| CFG | **3.5** (CFG 1 → blur on this stack) |
| Steps | **28–30** |
| Neg | **on** at 3.5 |
| LoRA clip | **0** |
| PE / Turbo / Lightning | **OFF** for ID |

## Boot install (template)
<!-- created: 2026-12-10T22:03:00-08:00 -->

`boot_pre.sh` calls `install_qwen_speed_nodes.sh` when `INSTALL_QWEN_SPEED=1` (default).

Latches to `/workspace/ComfyUI` or `/ComfyUI`:

1. **KJNodes** → `PathchSageAttentionKJ` (`sageattn_qk_int8_pv_fp16_cuda`)
2. **sageattention** pip (or `SAGE_ATTN_WHEEL=…whl`)
3. **T8 BlockCache** → `QwenImage21BlockCacheT8` — lock **0.03 / 0.15 / two_stage / split 0.35 / stride 8 / hits 2 / cpu / 0.1–0.9**  
   <!-- updated: 2026-12-10T22:21:00-08:00 — measured L40S ~60–100s → ~35s/gen -->

Idempotent git: missing → clone; `.git` → `pull --ff-only` (or skip if `QWEN_SPEED_GIT_UPDATE=0`); **never** `reset --hard`.

```bash
# one-shot after Comfy exists
curl -fsSL https://raw.githubusercontent.com/puppal1/rundrop-comfy-workflows/main/pod/install_qwen_speed_nodes.sh | bash
```

| Env | Meaning |
|---|---|
| `INSTALL_QWEN_SPEED=0` | skip on boot |
| `QWEN_SPEED_GIT_UPDATE=0` | don’t pull existing clones |
| `SAGE_ATTN_WHEEL` | force wheel URL |
| `COMFY_ROOT` | override Comfy root |

Restart Comfy after first install so nodes appear. Wire: `DiT → LoRA → Sage → BlockCache → Sampler`.
