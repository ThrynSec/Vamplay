# Vamplay

**100% Pure-Blood Human-First Video Editor, Motion Graphics & Compositing Suite** — zero FFmpeg, zero Python, zero C++ ML runtimes.

Built on **Blood `v0.0.26`**, **SerumUI**, **Angiogram** (Pure-Blood H.264/MPEG-4/VC-1 video decoding), **Korotkoff** (Pure-Blood audio decoding + AAC encoding), and **BloodSpark** (Pure-Blood AVX2 SIMD ML).

See [docs/software_design_document.md](docs/software_design_document.md) for the full architecture and phased roadmap.

## Workspace Layout

- `packages/core` (`bs_core`) — Declarative Project Graph, `.vmpl` JSON persistence, keyframe easing engine, parenting/null objects, Rev-style multi-stream packages, `.srt`/`.vtt` captions, and Typed Command Bus with deterministic Undo/Redo.
- `packages/media` (`bs_media`) — 100% Pure-Blood media decode/encode & frame cache (`angiogram` video + `korotkoff` audio/AAC + WAV/BMP/PPM I/O).
- `packages/render` (`bs_render`) — Deterministic 2D compositor (Rev quick layouts, blend modes, transitions, Camtasia annotations & privacy blur/pixelate, AgX/OCIO LUT presets, dynamic captions, audio mixdown, local export).
- `packages/ai` (`bs_ai`) — Pure-Blood SmartFocus (AI Auto Zoom & Pan) powered by `BloodSpark v0.1.2` + `needs`/`provide` service contracts for Phase 2+ GPU ML.
- `packages/studio` (`bs_studio`) — 4-zone Camtasia-class desktop GUI built with SerumUI (`pkg/ui` + `motion`).

## Build, Test & Run

### Windows (PowerShell)

```powershell
# Use an ASCII cache path if your Windows username contains accented characters
$env:BLOOD_CACHE_DIR = "C:\Users\Public\.blood-cache"

blood check
blood test bs_core bs_media bs_render bs_ai bs_studio
blood build bs_studio.main -o target/vamplay.exe
.\target\vamplay.exe
```

### Linux (WSL2)

```bash
export PATH="$HOME/.blood/bin:$PATH"
blood check
blood test bs_core bs_media bs_render bs_ai bs_studio
blood run bs_studio.main
```
