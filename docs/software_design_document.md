# Software Design Document (SDD): Bloodshot Studio — 100% Pure-Blood Video Editor, Motion Graphics & Compositing Suite

## 1. Executive Summary & Product Vision

This document defines the architecture, technical stack, component boundaries, and prioritized implementation roadmap for **Bloodshot Studio**, a **human-first, graphical desktop video editing and motion graphics application** written in **100% Pure Blood** — with **zero FFmpeg, zero Python, and zero C++ ML runtimes**.

### Core Philosophy

1. **Human-First Usability:** The primary user is a human creator. Every core workflow—interactive viewport manipulation, drag-and-drop multitrack timeline editing, Graph Editor curve sculpting, Bezier masking, Puppet rigging, and AI-assisted editing—must feel immediate, fluid, and tactile.
2. **100% Pure Blood Core (Zero FFmpeg):** Application state, UI, rendering, 3D, video/audio codecs (`angiogram` + `korotkoff`), MCP networking, and ML orchestration (`bloodspark`) are all written in Pure Blood (`Blood v0.0.26` + `SerumUI` + `Bloodshot` + `Angiogram` + `Korotkoff` + `BloodSpark`).
3. **Import-First Camtasia Clone First, After Effects Second (With Instant Low-Effort Wins):**
   * **Phase 1 Focus:** Deliver an actual **Camtasia-class** rapid creation tool using an **import-first** workflow (bundled multi-stream Rev packages from imported media, one-click layouts, annotations, dynamic captions, SmartFocus auto-zoom, quick export). Live screen/webcam capture is explicitly deferred to a far-away milestone.
   * **Immediate AE Quick Wins:** Whenever an After Effects capability is low-effort because the Project Graph or compositor already supports it (e.g., keyframeable transforms, blend modes, parenting, null objects, nested pre-comps, OCIO/LUTs, data-driven JSON/CSV), integrate it immediately.
   * **Phase 2+ Focus:** Layer on deep **After Effects-class** compositing, Graph Editor, Bezier/Puppet tools, 3D workspace controls, VFX, and GPU-accelerated Pure-Blood ML.
4. **Target Platforms & Project Format:**
   * **Targets:** **Windows x64** (native) and **Linux x86_64** (tested via WSL2).
   * **Project Format:** **`.bshot`** — deterministic JSON Project Graph manifest (`project.bshot` bundle / file) with a project-local cache (`bsqlite` + decoded frame/waveform artifacts).
5. **MCP Server as a Secondary, Zero-Rewrite Adapter:** The Model Context Protocol (MCP) server is **not** a Phase 1 deliverable. By routing all human GUI actions through a **Typed Command Bus** over a **Declarative Project Graph**, adding an MCP server later requires only a thin protocol adapter—with zero rewrite of the editor.

---

## 2. Technology Stack & Component Roles

| Layer | Technology | Role in the Application | Key Constraints & Realities |
| :--- | :--- | :--- | :--- |
| **Core Language & Runtime** | **Blood** (`v0.0.26`) | Application state, Project Graph, Command Bus, undo/redo, `needs`/`provide` service boundaries, structured concurrency, `.bshot` serialization (`std.json`). | Pinned to `v0.0.26` across Windows x64 and Linux (WSL2). Unaudited crypto/TLS—do not use Blood TLS directly for production cloud auth. |
| **Application Chrome & Inspector UI** | **SerumUI** (`github:rishabhx29/serumui` on `pkg/ui` + `ui.kit` + `motion`) | Outer shell: sidebars, tabs, command palette, file tree, ruler, equaliser, toasts, toggles, steppers, and 6 Blood-family palettes. | Built on `pkg/ui` (`v.col/row/stack/scroll/grid/list`). **`v.canvas` is capped at** $\le 256$ **strokes and** $\le 128$ **triangles**—never use `v.canvas` for heavy viewports, dense audio waveforms, or Puppet meshes. |
| **Video Codec Engine** | **Angiogram** (`github:sithtoast/angiogram@v0.3.1`) | 100% Pure-Blood video decoding (`angiogram.h264`, `angiogram.mpeg4`, `angiogram.vc1`) and deinterlacing (`angiogram.deinterlace`), zero FFmpeg. | Pure-Blood decoders work cross-platform on Windows & Linux without macOS FFI. Paired with our pure-Blood container demuxer/muxer (MP4/ISO-BMFF, Annex-B `.h264`, image sequences, raw/GIF/BMP/PPM). |
| **Audio Codec Engine** | **Korotkoff** (`github:sithtoast/korotkoff@v0.4.0`) | 100% Pure-Blood audio decoding (AAC, AC-3/E-AC-3, ALAC, FLAC, MP2, MP3, Opus, Vorbis, WAV/PCM) and pure-Blood **AAC encoding**. | Zero C, zero FFmpeg, `caps: []` (no host permissions needed). Exact frame seeking and interleaved `f32` PCM output. |
| **Rendering, 3D, VFX & Audio Engine** | **Bloodshot** (`github:anomalyco/bloodshot`) | Deterministic per-frame 2D/3D compositing, OpenPBR, SDF modeling, glTF/GLB, AgX/OCIO grading, planar/point tracking, kinetic typography, `BeatGrid` audio, BS.1770-4 mastering. | Upstream targets Blood `0.0.23`; isolated behind our `RenderBackend` contract so we can run a native `0.0.26` Pure-Blood 2D/compositing renderer immediately and bridge/integrate Bloodshot 3D modules cleanly. |
| **Pure-Blood ML Engine** | **BloodSpark** (`github:gl00mt1t4n/bloodspark@v0.1.2`) | Zero-FFI pure-Blood tensor/MLP engine (`std.simd` AVX2, `StoragePool` arena with zero heap allocs, autograd, `BSPK` checkpoints). Used immediately for SmartFocus (Auto Zoom/Pan) and activity classifiers. | `v0.1.2` is single-threaded CPU-only (`f32`/`f64` dense MLPs). Heavy models (Whisper, SAM 2, video inpainting) are abstracted behind `needs`/`provide` services until `v0.2`–`v0.4` or custom WGSL compute kernels land. |
| **Custom Creative Widgets** | **Custom Blood (`pkg/ui` + Offscreen Framebuffers)** | Interactive Viewport, Multitrack Drag-and-Drop Timeline, Graph Editor, Bezier Pen/Mask overlay, Puppet Mesh Pin overlay. | Render video frames, waveforms, and dense overlays to offscreen RGBA buffers/textures displayed via `v.image`, layered inside `v.stack` with `v.on_input` handlers and lightweight `v.canvas` gizmos. |

---

## 3. High-Level System Architecture

```text
+-------------------------------------------------------------------------+
|                       HUMAN GUI LAYER (Blood + SerumUI)                 |
|  +------------------+  +------------------------+  +-----------------+  |
|  | Media Bin &      |  |  Interactive Viewport  |  | Context-Aware   |  |
|  | Tool Tabs        |  |  (v.stack: RGBA Frame  |  | Inspector       |  |
|  | (Media/Annot/FX) |  |   + Gizmos + Guides)   |  | (SerumUI kit)   |  |
|  +------------------+  +------------------------+  +-----------------+  |
|  +-------------------------------------------------------------------+  |
|  |  Multitrack Timeline / Keyframe Lanes / Captions / Graph Editor   |  |
|  |  (Custom tracks + SerumUI ruler/tabs/equaliser/transport)         |  |
|  +-------------------------------------------------------------------+  |
+------------------------------------+------------------------------------+
                                     | Dispatches Typed Commands
                                     v
+-------------------------------------------------------------------------+
|              TYPED COMMAND BUS & UNDO/REDO ENGINE (Blood)               |
|   - Every human edit & future MCP call is a serializable Command        |
|   - Atomic transactions, drag coalescing, deterministic Undo/Redo       |
+--------------------+----------------------------------+-----------------+
                     | Mutates                          ^ Future Secondary
                     v                                  | Adapter
+------------------------------------------+   +--------------------------+
|   DECLARATIVE PROJECT GRAPH (.bshot)     |   |   MCP SERVER (Phase 4)   |
|  - Compositions, Tracks, Rev Packages    |   |  (Blood jsonrpc / stdio) |
|  - Keyframes, Curves, Expressions        |   |  Translates LLM tools -> |
|  - Annotations, Transitions, Effects     |   |  Typed Commands + QA     |
|  - Captions (.srt/.vtt), Markers         |   +--------------------------+
+----------+--------------------+----------+
           |                    |
           v                    v
+-----------------------+  +----------------------------------------------+
| PURE-BLOOD MEDIA &    |  |    PURE-BLOOD AI SERVICES (needs / provide)  |
| COMPOSITING PIPELINE  |  |  - SmartFocusService (BloodSpark v0.1.2 MLP) |
| - Angiogram (Video)   |  |  - TranscribeService (Future v0.3 / WGSL)    |
| - Korotkoff (Audio)   |  |  - MatteService (Future v0.2 / WGSL)         |
| - Pure-Blood MP4/WAV  |  |  - InpaintService (Future v0.4 / WGSL)       |
|   Demux / Mux         |  |  - ScriptService (Future LLM / local)        |
| - Compositor & Audio  |  +----------------------------------------------+
|   Mixer + Export      |
+-----------------------+
```

### 3.1 Critical Architectural Rules

1. **Never Exceed `pkg/ui` `v.canvas` Limits:** Because `v.canvas` is limited to $\le 256$ strokes and $\le 128$ triangles, use `v.canvas` strictly for lightweight vector overlays (selection bounding boxes, anchor points, playhead line, guides, active Bezier curves). Render composited video frames and dense waveforms into RGBA pixel buffers displayed via `v.image` and memoized containers (`v.col_rev` / `v.row_rev`).
2. **Isolate All ML Behind Blood `needs` / `provide` Services:** Define pure-Blood service contracts (`SmartFocusService`, `TranscribeService`, `MatteService`, `InpaintService`, `ScriptService`) from Day 1.
3. **Command Coalescing:** Dragging a slider, scrubbing a timeline clip, or pulling a gizmo handle fires 60–120 events per second. The Command Bus supports *preview/transient mutations* during drag and commits a single atomic Undo entry on pointer-up.
4. **Deterministic Frame Addressing & `.bshot` Persistence:** Every frame at timestamp $t$ is a pure function of `(ProjectGraph, t, MediaCache)`. Projects save and load cleanly as `.bshot` JSON manifests with deterministic round-trip serialization.
5. **100% Pure-Blood Media Pipeline:** Video streams decode through `angiogram` (`angiogram.h264`, `angiogram.mpeg4`, `angiogram.vc1`, `angiogram.deinterlace`) and audio streams decode/encode through `korotkoff` (WAV/FLAC/MP3/AAC/Opus/Vorbis/ALAC/AC-3 decode + AAC encode), paired with pure-Blood container parsers/muxers (MP4/ISO-BMFF, Annex-B H.264, WAV, PPM/BMP/PNG/GIF).

---

## 4. Workspace Architecture (`bloodshot-studio`)

```text
bloodshot-studio/
├── workspace.blood
├── docs/
│   └── software_design_document.md
└── packages/
    ├── core/          # Project Graph, .bshot serializer, Keyframes, Rev Packages, Captions, Command Bus & Undo/Redo
    ├── media/         # Pure-Blood MediaCodecService (angiogram video + korotkoff audio + MP4/WAV/image container I/O + frame cache)
    ├── render/        # Deterministic 2D Compositor (blend modes, transforms, annotations, captions, transitions, LUTs/color, audio mixer, export)
    ├── ai/            # Pure-Blood ML services (SmartFocusService on BloodSpark v0.1.2 + contracts for future models)
    └── studio/        # Desktop GUI binary (SerumUI 4-zone Camtasia shell, Interactive Viewport, Multitrack Timeline, Inspector, Export Modal)
```

---

## 5. Phased Delivery Roadmap

### Phase 1: Pure-Blood Camtasia Clone (Import-First) + Low-Effort AE Quick Wins
* **Goal:** Ship a fast, polished, human-first Camtasia-class desktop video editor written in 100% Pure Blood (Windows x64 + Linux WSL2).
* **Deliverables:**
  * **SerumUI 4-Zone Desktop Shell:** Left Tool Rail (Media Bin, Library/Rev Layouts, Annotations, Transitions, Behaviors, Visual Effects, Captions, SmartFocus), Center Interactive Viewport with zoom/pan/gizmos/snapping/aspect guides, Right Context-Aware Properties Inspector, Bottom Multitrack Timeline with transport, ruler, playhead, waveform/clip blocks, and zoom.
  * **Project Graph, Command Bus & `.bshot` Format:** Full deterministic Undo/Redo, command coalescing, save/load `.bshot`.
  * **Pure-Blood Media Engine:** `angiogram` (H.264/MPEG-4/VC-1 decode + deinterlace), `korotkoff` (WAV/MP3/FLAC/AAC/Opus/Vorbis decode + AAC encode), pure-Blood MP4/WAV/image sequence demux/mux, and frame cache.
  * **Import-First Rev-Style Multi-Stream Packages:** Bundle imported `[Screen, Webcam, System Audio, Mic Audio]` into one timeline clip with one-click Quick Layouts (*Screen Only*, *Camera Only*, *Balanced Split*, *Picture-in-Picture*, *Vertical 9:16*), Split-and-Switch, canvas background, rounded corners, and drop shadow.
  * **Camtasia Creation Tools:** Annotations & Callouts (arrows, callout boxes, shapes, blur/pixelate regions, text, device frames), Behaviors & Scene Transitions (fade, dissolve, slide, wipe, zoom), Stylized Effects (drop shadow, border, vignette, CRT/tint, LUT/color grading), Dynamic & Closed Captions (`.srt`/`.vtt` import/export + animated caption styles).
  * **Instant AE Quick Wins:** Keyframeable transforms (Linear, Ease-In, Ease-Out, Ease-In-Out), Parenting & Null Objects, Blend Modes (Normal, Multiply, Screen, Overlay, Add), Adjustment Layers, Nested Pre-Compositions, Percentage-Based Safe Guides (`16:9`, `9:16`, `1:1`).
  * **Pure-Blood SmartFocus (AI Auto Zoom & Pan):** Powered by BloodSpark `v0.1.2` dense MLP scoring focus/cursor points to auto-generate smooth zoom/pan keyframes.
  * **Export Queue:** Local deterministic export (WAV/AAC audio via `korotkoff`, image sequence / PPM / BMP / GIF / MP4 container export).

### Phase 2: Core After Effects Motion Graphics & Pure-Blood GPU ML
* Interactive Graph Editor (Value & Speed curves with Bezier handles), Bezier Pen Tool & masks, procedural shape layers + SVG/Lottie import, Chroma Keying & Unmult, Planar/Point Tracking UI, Warp Stabilizer, Time Remapping, Auto-Sync Media (FFT), Audio Effects & Audio-to-Keyframes, Data-Driven (`JSON`/`CSV`) Animation, and Pure-Blood GPU ML services (Transcription/Text-Based Editing, AI BG Removal, Roto Brush, Content-Aware Fill).

### Phase 3: Native 3D Workspace, Puppet Rigging & Templates
* Full Bloodshot 3D viewport gizmos (orbit/pan/zoom, primitives, lights, physical DOF cameras, glTF/GLB, OpenPBR, VFX simulations), Puppet Tool (2D Delaunay mesh + ARAP/BBW GPU solver), Per-Character 3D Text Animators, Expressions Engine, Reusable Motion Templates, 3D Camera Tracker.

### Phase 4+: MCP Server, Live Screen/Webcam Capture, Extensibility & Cloud
* Integrated MCP Server over the Typed Command Bus, **Live Screen/Webcam/Audio Capture** (deferred from Phase 1), Plugin/Scripting API, Collect Files archival, SCORM interactive export, Cloud Review portal, Team Projects.
