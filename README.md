# Abiotic Factor — Lossless Culling, Load-Zone Stutter & AMD Optimization

A **100% lossless, client-side, multiplayer-safe** Unreal Engine `5.4.4` (DX12) configuration mod for **Abiotic Factor**, tuned for **AMD Radeon RX 9070 XT (16 GB VRAM)** + **AMD Ryzen 7 9700X (8C/16T)** (works on any 12 GB+ AMD GPU; adjust `r.Streaming.PoolSize` for lower-VRAM cards).

## What It Fixes (Zero Visual or Gameplay Downgrade)
1. **Corner White Flashes / Premature Occlusion Culling:**
   - Disables 1-frame-lagged occlusion queries (`r.AllowOcclusionQueries=0`, `r.HZBOcclusion=0`) and enables a full opaque depth pre-pass (`r.EarlyZPass=2`) so hardware Hi-Z rejects hidden pixels before shading without any corner pop-in.
2. **Load-Zone Traversal Stutters:**
   - **8 GB Texture Streaming Pool (`Scalability.ini`):** Overrides `sg.TextureQuality=3`, which otherwise clamps `r.Streaming.PoolSize` to `1000 MB` (1 GB) and causes constant VRAM eviction across sector boundaries.
   - **Time-Sliced Level Streaming & Async GC:** Enables `s.AsyncLoadingThreadEnabled=1`, caps per-frame `AddToWorld`/component registration to `2.0 ms`, and disables stop-the-world GC freezes on sector unload (`s.ForceGCAfterLevelStreamedOut=0`) in favor of incremental, multithreaded GC.
   - **DX12 PSO Disk Caching:** Enables load-time shader creation (`r.CreateShadersOnLoad=1`) and persistent DX12 PSO disk caching (`r.D3D12.PSO.DiskCache=1`).
3. **AMD RDNA 4 / Multi-Core DX12 Throughput:**
   - Enables engine-validated **Async Compute** for RDG & Lumen (`r.RDG.AsyncCompute=1`, `r.Lumen.*.AsyncCompute=1`) plus parallel DX12 base-pass, shadow, and translucency command recording.

## Install & Instant Rollback
Zero files inside the Steam game folder are modified — only `%LOCALAPPDATA%\AbioticFactor\Saved\Config\Windows\Engine.ini` and `Scalability.ini` are written.

```powershell
# Install (automatically backs up any existing Engine.ini / Scalability.ini)
powershell -ExecutionPolicy Bypass -File .\install.ps1

# 1-Click Rollback (restores backups or removes installed files)
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

## Notes & UE 5.4.4 Gotchas
- **Read-Only protection:** Abiotic Factor (UE 5.4.4) prunes non-default `Engine.ini` and `Scalability.ini` on exit if writable; `install.ps1` automatically marks both files Read-Only so they persist across sessions (and `uninstall.ps1` clears Read-Only before rolling back).
- **Multiplayer safe:** 100% client-side rendering/streaming configuration; friends do not need this installed.
- **VRAM adjustment:** For 8 GB GPUs, change `r.Streaming.PoolSize=8192` to `4096` in both `config/Engine.ini` and `config/Scalability.ini` before installing.
- Do **not** set `r.RHIThread.Enable=1` (it is a console command in UE 5.4, not a CVar) or `r.RDG.AsyncCompute=2` (triggers a DX12 `CopyCommandList->Close() E_INVALIDARG` barrier crash in UE 5.4).
