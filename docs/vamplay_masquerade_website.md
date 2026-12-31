# Vamplay

**Video Editing, Motion Graphics & Compositing — Reborn in Pure Blood.**  
*Part of the **Masquerade Suite** alongside **Vampix**, **Vampen**, and **Vampoly**.*

---

## Hero

### Cut fast. Animate deep. Zero bloat.
**Vamplay** is the desktop video editor and motion workstation of the **Masquerade Suite**. It combines the instant, drag-and-drop speed of a modern tutorial and creator editor with the keyframe precision, nested compositions, and compositing power of a motion graphics suite—all compiled to a single, lightweight native binary in **100% Pure Blood**, with **zero FFmpeg**, **zero Electron**, and **zero cloud lock-in**.

- **Native Speed:** Instant startup, GPU-composited live preview, and sample-accurate 48 kHz stereo audio.
- **Zero External Codecs:** Powered end-to-end by Pure-Blood media engines (**Angiogram** for H.264 video, **Korotkoff** for multi-format audio & AAC, and **BloodSpark** for local SIMD AI).
- **One Cohesive Studio:** Built on **Vampire BloodUI** (`Vampix Red`, `Studio Blue`, and `Vampix Light` themes) so your muscle memory transfers effortlessly across the entire Masquerade Suite.

---

## Why Vamplay?

Most creators are forced to choose between two extremes: simple editors that hit a wall the moment you need real animation, or bloated legacy suites that take 20 seconds to open and lock your projects behind subscriptions.

**Vamplay bridges both worlds:**

| Creator Workflow | Motion Graphics Power |
| :--- | :--- |
| Drag-and-drop **Transitions**, **Behaviors**, **Visual FX**, and **Annotations** directly onto timeline clips | Per-property **Keyframe Lanes**, **Null Objects**, **Layer Parenting**, and **Nested Pre-Compositions** |
| **Rev Multi-Stream Packages** for instant PiP, Split-Screen, 9:16 Social, and Studio Backdrops | Interactive **Graph Editor** with real-time **Value** and **Speed** curve sculpting |
| **BloodSpark SmartFocus** local auto-zoom keyframing | 8 Blend Modes, `.cube` 3D LUT color grading, Chroma Keying, and Gaussian Blur |
| Native **`.SRT` / `.VTT`** caption import, editing & burn-in | Direct **Viewport Transform Gizmo** with live safe-area & 9:16 vertical social guides |

---

## Core Features

### 1. Real-Time Multitrack Timeline
Edit smoothly without fighting the interface:
- **Direct Manipulation:** Scrub the playhead, drag clips across time and tracks, edge-drag to trim, and snap magnetically to clip boundaries and playhead markers.
- **Cross-Panel Drag-and-Drop:** Drag transitions onto clip in/out edges, visual effects or behaviors onto clip bodies, and imported media straight from the scrollable Media Bin onto any track.
- **Smart Track Compression:** Automatically compresses track heights so up to **8 tracks stay visible simultaneously** without scrolling, then transitions smoothly into vertical scrolling for larger edits.
- **Full Keyboard Control:** `Space` Play/Pause, `J`/`K`/`L` shuttle, `Left`/`Right` frame stepping, `S` split, `Del`/`Backspace`/`X` delete (`Shift` for ripple delete), `Ctrl+Z`/`Ctrl+Y` deterministic Undo/Redo, and `?` for the built-in shortcut cheat sheet.

### 2. Live Interactive Viewport
- **Scroll-to-Zoom (`25%` – `400%`):** Zoom in smoothly on fine compositing details directly with your mouse wheel or snap back to `Fit` with `0`.
- **On-Canvas Transform Gizmo:** Select any clip to reposition or `Shift`-scale directly on the live preview with optional broadcast safe-area and 9:16 vertical social framing guides.
- **Adaptive Preview Resolution:** Switch between `Full`, `Half`, and `Quarter` preview resolution in one click to keep playback locked at full framerate on any machine.

### 3. Motion Graphics Built In
Switch the bottom dock between **Timeline**, **Keyframes**, and **Graph** at any time:
- **Keyframe Lanes & Easing:** Animate Position, Scale, Rotation, and Opacity with per-keyframe easing (`Linear`, `EaseIn`, `EaseOut`, `EaseInOut`, `Hold`).
- **Parenting, Null Objects & Pre-Comps:** Build hierarchical motion rigs with Null Controllers and isolate complex animations into tabbed Nested Pre-Compositions.
- **Interactive Graph Editor:** Sculpt motion curves visually with both Value and Speed graph views.

### 4. Sample-Accurate 48 kHz Stereo Audio
- Multi-track stereo mixing with per-track Mute/Solo, clip gain, and anti-click edge fades.
- Non-blocking native OS audio streaming and live 5-band level metering.
- Pure-Blood decoding for `.wav`, `.mp3`, `.flac`, `.ogg`, `.opus`, and `.mp4`/`.mkv` AAC tracks.

### 5. Clean, Crash-Safe `.vmpl` Projects & Local Export
- **`.vmpl` Project Format:** Human-inspectable, atomic-saved project manifests with background crash-recovery autosave (`.vamplay_autosave.vmpl`) and one-click missing-media relinking.
- **Pure-Blood Export Queue:** Export locally to **ISO-BMFF `.mp4`**, **Animated `.gif` (`GIF89a`)**, **24-bit WAV**, **Korotkoff AAC**, **BMP/PPM sequences**, **`.srt`/`.vtt` captions**, and **Bloodshot `.blood` film scripts**—with zero external binaries required.

---

## Inside the Masquerade Suite

Vamplay is designed from day one to feel at home next to its sibling applications:

- **Vampix** — Raster photo editing, retouching, and digital painting (`.vmpx`)
- **Vamplay** — Video editing, motion graphics, and compositing (`.vmpl`)
- **Vampen** — Vector illustration, typography, and layout
- **Vampoly** — 3D modeling, look-dev, and spatial design

Shared design language via **Vampire BloodUI**, unified keyboard ergonomics, and a single philosophy: **fast, local-first, native creative tools that respect your hardware and your craft.**

---

## Technical Highlights

- **Language & Runtime:** 100% Pure Blood (`v0.0.26`) — native x64 binary, zero runtime dependencies
- **Platforms:** Windows (native GUI executable) & Linux (native / WSL2)
- **Media Stack:** `angiogram` (H.264), `korotkoff` (Audio decode + AAC encode), `bloodspark` (SIMD ML SmartFocus), Pure-Blood ISO-BMFF & Matroska demuxers/muxers
- **Project Format:** `.vmpl` (JSON manifest, atomic saves, autosave recovery)
- **UI Kit:** `vampire_ui` (WCAG 2.1 AA contrast verified across `Vampix Red`, `Studio Blue`, and `Vampix Light`)

---

## Roadmap Preview

Vamplay is actively evolving across four milestones:
- **Now Available:** Full NLE Timeline, Rev Layouts, Annotations, Transitions, Visual FX, Captions, SmartFocus, Keyframe Lanes, Parenting, Nulls, Nested Pre-Comps, Interactive Graph Editor, 48 kHz Stereo Audio, and Pure-Blood `.mp4`/`.gif` Export.
- **Up Next:** Bezier Pen & Vector Masks, Procedural Shape Layers, Motion Tracking, Time Remapping, Local GPU Whisper Text-Based Editing, Native 3D Workspace, Puppet Mesh Rigging, and Live Screen/Camera Capture.
