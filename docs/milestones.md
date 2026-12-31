# Bloodshot Studio — Production Engineering Milestones

Building a **professional-grade, 100% Pure-Blood** video editor and motion graphics suite (zero FFmpeg, zero external ML runtimes) is a deep systems-engineering project. Rather than bundling huge subsystems into tiny checkboxes, this roadmap breaks the work into **25 realistic, production-scoped milestones** grouped into **4 Releases**, each with hard performance, correctness, and usability acceptance gates.

---

## Release 1: Functional Camtasia-Class Video Editor (`M0–M14`)
*Goal: A rock-solid, frame-accurate, tactile, and visually polished 100% Pure-Blood Camtasia replacement — from media decode and real-time A/V playback to direct mouse editing, playable `.mp4` export, and a full studio skinning pass.*

### M0 — Workspace Skeleton & Dependency Proof *(Completed)*
* 5-package Blood `v0.0.26` workspace (`bs_core`, `bs_media`, `bs_render`, `bs_ai`, `bs_studio`) pinning `angiogram`, `korotkoff`, `bloodspark`, and `serumui`.
* **Gate:** Clean `blood check`, passing unit tests, native Windows binary built.

### M1 — Live GPU Texture Pipeline & Real-Time Playback Clock
* Bridge `bs_render.RgbaFrame` directly to `pkg/ui` GPU textures (`ui.ImageId` / `v.image`) with zero redundant per-frame heap allocations.
* High-precision frame-paced playback loop (`std.perf.now_ns()`), dropped-frame handling, J/K/L shuttle speeds (`0.5x`, `1x`, `2x`, `-1x`), frame-step (`,`, `.`), and proxy resolution scaling (`Full`, `Half`, `Quarter`).
* **Gate:** 60fps sustained UI + 30/60fps composited preview playback at Half resolution with $< 2\text{ ms}$ texture upload overhead.

### M2 — Pure-Blood Container Demuxing (ISO-BMFF `.mp4`/`.mov` & `.mkv`)
* Full ISO-BMFF parser (`ftyp`, `moov`, `trak`, `mdia`, `minf`, `stbl`: `stsd`/`avcC`/`esds`, `stts`, `ctts`, `stsc`, `stsz`, `stco`/`co64`, `stss`, `elst` edit lists) + fragmented MP4 (`moof`/`traf`/`trun`) support.
* Feed extracted H.264/MPEG-4/VC-1 packets into `angiogram` and AAC/ALAC/MP3/Opus/AC-3 packets into `korotkoff`.
* Matroska/WebM (`.mkv`/`.webm`) EBML demuxer for OBS/screen-recorder recordings.
* **Gate:** Reliably opens real-world recordings from OBS, Windows Snipping Tool, macOS QuickTime, iPhone/Android cameras, and YouTube downloads with exact duration, FPS (including VFR handling), and PTS/DTS ordering.

### M3 — Random-Access Frame Cache, GOP Seeker & Disk Thumbnail Store
* Keyframe-indexed GOP seeking (`stss` binary search + decode-forward to target PTS) so scrubbing anywhere in a 60-minute video responds in $< 50\text{ ms}$.
* Multi-tier cache: bounded LRU RAM ring buffer for decoded RGBA frames + persistent project-local disk cache (`bsqlite` index + compressed thumbnail strips + audio peak `.peaks` files).
* Background worker pool (`std.tasks` / scoped tasks) pre-decoding lookahead frames without blocking the UI thread.
* **Gate:** Smooth scrubbing across a 30-minute 1080p60 H.264 file without UI stalls or unbounded RAM growth (hard memory cap enforced).

### M4 — Pure-Blood Audio Engine: Resampling, Mixing & OS Audio Output
* High-quality polyphase/sinc sample-rate converter (e.g., 44.1kHz -> 48kHz) and channel upmix/downmix (mono/stereo/5.1 -> stereo).
* Lock-free ring buffer feeding native OS audio output (**Windows WASAPI** + **Linux PulseAudio/PipeWire/ALSA** behind `AudioOutputService`).
* Audio-clock-mastered A/V synchronization, per-track Mute/Solo/Pan/Gain (dB), clip fades, and real-time RMS/peak metering.
* **Gate:** $< 15\text{ ms}$ A/V sync drift over a 30-minute playback; zero audio crackles/underruns while scrubbing or toggling tracks.

### M5 — TrueType/OpenType Typography & Vector Rasterization Engine
* Pure-Blood font discovery + TrueType/OpenType glyph outline parser & anti-aliased SDF/coverage rasterizer (kerning, line wrapping, UTF-8/emoji fallback, stroke/outline, drop shadow, background pills).
* Sub-pixel anti-aliased 2D vector primitives (rounded rects, arrows with configurable heads/tails, callout speech bubbles, circles, dashed strokes, gradients).
* **Gate:** Crisp, retina-sharp typography and callout shapes rendered directly into the compositor at any zoom level (`25%` to `400%`).

### M6 — Production 2D Compositor, Color Pipeline & GPU Acceleration
* Bilinear/bicubic/Lanczos resampling for arbitrary 2D affine transforms (position, scale, rotation, anchor point) with alpha premultiplication done right.
* Full blend mode suite (`Normal`, `Multiply`, `Screen`, `Overlay`, `Soft Light`, `Hard Light`, `Add`, `Difference`), track mattes, masks, and Adjustment Layers.
* Linear-light color pipeline, 1D/3D `.cube` LUT loader, AgX filmic tone mapping, and separable Gaussian blur + pixelate + chroma key shaders (moving hot pixel loops to WGSL/Metal/D3D12 compute where available).
* **Gate:** 1080p30 real-time compositing of 5+ stacked layers (Rev PiP + Blur Box + Callout + Captions + LUT) without dropping frames.

### M7 — Crash-Safe `.bshot` Project Bundle & Asset Management
* `.bshot` directory bundle (`manifest.json` + atomic write-rename saves, `cache.sqlite`, `peaks/`, `thumbs/`, `proxies/`).
* Auto-save timer, crash recovery journal, missing-media relink dialog, and native OS file picker + drag-and-drop media import.
* **Gate:** Killing the process mid-edit recovers the project to the last committed command with zero corruption.

### M8 — Interactive Multitrack Timeline (Direct Manipulation)
* Custom pointer state machine (`v.on_input`): click-and-drag playhead scrubbing, drag clips across time & tracks, trim left/right edges with live slip/ripple feedback, marquee multi-select, magnetic snapping (playhead, clip edges, markers, grid).
* Continuous horizontal/vertical zoom (zoom-to-cursor with `Ctrl+Wheel`), horizontal/vertical scrolling, track resizing, and waveform/thumbnail strips rendered inside clip blocks.
* Full Command Bus drag coalescing (`begin_drag`/`commit_drag`) and complete keyboard shortcut map (`Space`, `S`, `Ctrl+Z/Y`, `J/K/L`, `Del`, `Shift+Del`, `Ctrl+C/V/D`).
* **Gate:** Editing a 10-clip timeline feels as responsive as Camtasia/Premiere using only mouse + hotkeys.

### M9 — Interactive Viewport Camera & Transform Gizmos
* Viewport pan (`Space+Drag` / middle-click) and zoom (`Ctrl+Wheel`, Fit/100%/200%), live hover hit-testing of layers under the cursor.
* `v.canvas` transform gizmos ($\le 256$ strokes): bounding box, 8 scale handles (`Shift` aspect lock, `Alt` scale from center), rotation handle, anchor point tool, smart alignment snap lines (center X/Y, thirds, sibling edges), and percentage safe guides (`16:9`, `9:16`, `1:1`).
* Direct inline text editing for Callouts, Text Overlays, and Captions on the canvas.
* **Gate:** Positioning, resizing, rotating, and editing callouts directly on the canvas with visual snap feedback and single-step Undo.

### M10 — Camtasia Rev-Style Multi-Stream Packaging (Import-First)
* Dedicated **Bundle into Rev Package** workflow: select imported Screen + Webcam + System Audio + Mic Audio streams with automatic offset alignment.
* One-click Quick Layouts (*Screen Only*, *Camera Only*, *Balanced Split*, *Picture-in-Picture*, *Vertical 9:16 Social*) with animated layout transitions on **Split-and-Switch**.
* Global Rev styling: animated/gradient studio backgrounds, corner radius, padding, webcam framing/crop, drop shadow, and one-click audio cleanup presets (normalize, noise gate, voiceover ducking).
* **Gate:** Import 3 separate files -> bundle into 1 Rev clip -> split 4 times -> assign different layouts per segment -> plays seamlessly with smooth transitions.

### M11 — Full Camtasia Annotations, Transitions, Behaviors & Stylized FX
* Complete Annotations library: callouts with movable speech tails, sketch-motion animated arrows/boxes, cursor highlight/click rings, blur/pixelate privacy regions, spotlight dim, device frames (MacBook, iPhone, browser chrome).
* Drag-and-drop transitions between adjacent clips (Cross Dissolve, Dip to Black, Slide, Wipe, Zoom) and Behaviors (Pop-In, Slide, Drift, Pulse, Typewriter) with customizable In/During/Out curves.
* Stylized FX: Drop Shadow, Border, Vignette, CRT Retro, Color Tint, Device Frame, and `.cube` LUT picker.
* **Gate:** Dragging any annotation, transition, or effect onto a clip previews immediately and renders identically on export.

### M12 — Dynamic & Closed Captions Studio + BloodSpark SmartFocus
* Full Caption Editor panel: synchronized cue table, inline timing drag on the Caption track, animated social caption styles (*Bold Social*, *Karaoke Word-Highlight*, *Classic Subtitle*, *Minimal Bar*), and full `.srt`/`.vtt` import/export.
* **SmartFocus (`BloodSpark v0.1.2`):** import/place cursor focus markers or run BloodSpark MLP scoring to auto-generate smooth `EaseInOut` zoom & pan keyframe animations with visual zoom-region blocks on the timeline.
* **Gate:** Import a `.srt` file, style as Karaoke Social captions, apply SmartFocus auto-zoom to 3 screen regions, and preview in real time.

### M13 — Playable Video Export & Render Queue (100% Pure Blood)
* **Pure-Blood ISO-BMFF `.mp4` Muxer:** interleaves video stream + `korotkoff.aac` audio stream with `faststart` (`moov` before `mdat`) for instant web streaming.
* **Pure-Blood Video Encoders:**
  * Cross-platform Pure-Blood **H.264 baseline/main encoder** (starting with intra-frame + P-frame motion estimation) for universal `.mp4` delivery on Windows & Linux (with `angiogram` VideoToolbox hardware H.264/HEVC on macOS).
  * Pure-Blood **PNG** (DEFLATE) image sequence & **Animated GIF** (median-cut quantization + LZW) + **WAV / AAC** audio-only exports.
* Background **Export Queue** with multi-frame parallel rendering, real-time progress bar, ETA, cancel, and delivery presets (*YouTube 1080p60*, *Vertical 9:16*, *GIF*, *Podcast AAC*, *Captions*).
* **Gate:** Exported `.mp4` plays cleanly with exact A/V sync in VLC, Windows Media Player, Chrome, and uploads cleanly to YouTube.

### M14 — Studio Visual Skin & UI Polish Pass
* **Goal:** Elevate the first acceptable functional binary so it looks, feels, and responds like a real commercial creative suite (DaVinci / Camtasia / After Effects caliber).
* **Deliverables:**
  * Bespoke Bloodshot Studio design language over SerumUI tokens: refined dark/light studio surfaces, razor-sharp 1pt hairlines, color-coded track/clip/effect badges, and consistent spacing/typography hierarchy.
  * Custom vector icon set (`v.canvas` / crisp symbols) for tool rail, transport controls, track headers (mute/solo/lock/eye), razor/snap/magnet toggles, and gizmo handles.
  * Draggable split-pane dividers between Media/Tool Drawer, Viewport, Inspector, and Timeline, plus collapsible drawers and full-screen viewport preview.
  * Tactile micro-interactions: hover/press states, spring-animated drawers & toasts (`pkg/motion`), clean empty states, keyboard shortcut cheat-sheet overlay, and crisp timeline playhead/waveform visual polish.
* **Gate:** Visual QA pass across both Windows and Linux (WSL2) at `1080p` and `1440p`/HiDPI confirms zero clipped labels, zero awkward spacing, clear visual hierarchy, and studio-grade polish.

---

## Release 2: Core After Effects Motion Graphics (`M15–M18`)
*Goal: Transition from rapid tutorial editor to serious keyframe & compositing workstation.*

### M15 — Keyframe Lanes, Parenting, Nulls & Nested Pre-Compositions
* Expandable per-property keyframe lanes on the timeline (`Pos`, `Scale`, `Rotation`, `Opacity`, Effect params) with diamond markers, multi-keyframe selection, copy/paste, and time-stretch.
* Full Parenting chain picker, Null Objects, Adjustment Layers, and tabbed **Nested Pre-Compositions** with Collapse Transformations.

### M16 — Interactive Graph Editor (Value & Speed Curves)
* Toggleable timeline sub-view rendering interactive **Value Graphs** and **Speed Graphs** with draggable cubic Bezier handles, locked/broken tangents, Hold keyframes, and reusable easing curve presets.

### M17 — Bezier Pen Tool, Vector Masks & Procedural Shape Layers
* Interactive Bezier Pen tool for layer masks (feathering, expansion, inverted, per-mask Add/Subtract/Intersect blend modes, animated mask paths).
* Procedural Shape Layers (Repeaters, Trim Paths, Wiggle Paths, Zig-Zag, Merge Paths) + native **SVG** & **Lottie** import.

### M18 — Keying, Tracking, Time Remapping & Pure-Blood Audio DSP
* **Chroma Keying** (green/blue screen, spill suppression, matte choker, edge feather) + **Native Unmult**.
* **Planar & Point Motion Tracking UI** (bridging Bloodshot's tracker) + **Warp Stabilizer** + **Time Remapping** & Optical Flow frame blending.
* **Auto-Sync Multi-Cam & Audio** (Pure-Blood FFT cross-correlation), Parametric EQ, Compressor, Gate, **Audio-to-Keyframes**, and **Data-Driven (`JSON`/`CSV`) Animation**.

---

## Release 3: Pure-Blood GPU ML & Native 3D / Puppet (`M19–M22`)
*Goal: Activate heavy Pure-Blood AI and unlock Bloodshot's 3D/VFX engine for human artists.*

### M19 — Pure-Blood GPU ML Services (`BloodSpark v0.2–v0.4` / WGSL Compute)
* **Whisper Transcription & Text-Based Video Editing:** local Pure-Blood STT -> edit transcript text in SerumUI `text_editor` to `RippleDelete` video ranges automatically.
* **AI Webcam Background Removal** (real-time matting without green screen) & **AI Roto Brush** (point/box prompts with `bsqlite` disk-cached alpha mattes).
* **Content-Aware Video Inpainting** (temporal optical-flow + GPU fill).

### M20 — Native 3D Workspace UI (Bloodshot 3D Backend)
* Interactive 3D viewport camera (orbit/pan/zoom), 3D transform gizmos, parametric 3D primitives, lights, physical DOF & motion-blur cameras, glTF/GLB import, OpenPBR materials, HDR IBL, and VFX simulation inspector (particles, fluids, smoke, fracture).

### M21 — Puppet Tool (2D Mesh Rigging & Deformation)
* Pure-Blood 2D Delaunay triangulation of raster/vector layers, interactive Position/Starch/Bend/Advanced pins, and real-time ARAP/BBW GPU mesh deformation.

### M22 — Expressions Engine, Per-Character 3D Text & Reusable Motion Templates
* Sandboxed Pure-Blood Expressions evaluator (`wiggle`, `loopOut`, `previousKey`/`nextKey`, audio amplitude links).
* Per-Character 3D Text Animators, Text on a Path, Variable Font Axis keyframing, and Reusable Motion Templates (Master Properties + Responsive Time protected regions).

---

## Release 4: MCP Server, Live Capture & Ecosystem (`M23–M25`)
*Goal: Open Bloodshot Studio to AI agents, live recording, and team workflows.*

### M23 — Integrated Pure-Blood MCP Server
* Thin Pure-Blood `jsonrpc` (stdio/SSE) adapter over the existing **Typed Command Bus** + Bloodshot deterministic frame inspection (`--pick`, `measure`, `qa`) so AI agents can inspect, edit, and verify projects with zero editor rewrite.

### M24 — Live Screen, Webcam & Audio Capture
* Native OS screen capture (Windows DXGI Desktop Duplication + Linux PipeWire/Portal), webcam capture, and system/mic audio recording directly into `.bshot` Rev packages with cursor/click telemetry for SmartFocus.

### M25 — Extensibility, Archival & Collaboration
* Collect Files archival (`zip`/`tar`), sandboxed Blood/WASM Plugin API, SCORM interactive HTML5 export, Cloud Review portal (hardened TLS/OAuth), and multi-user Team Projects.
