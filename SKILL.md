---
name: Playable 3D Web Demo Pipeline
description: Build high-craft, mobile-ready 3D playable web demos using Grok Imagine references, headless Blender 5.x GLB pipelines, Three.js WebGL2, and multi-touch mobile controls.
---

# Playable 3D Web Demo Pipeline

Use this workflow to build high-craft, playable 3D browser games and interactive web demos that match real 3D production quality on both desktop and mobile.

## Phase 1: Benchmark and Reference Sheets
1. Inspect the inspiration or target experience thoroughly: read linked repos, technical writeups, shaders, audio notes, and live demos to understand the real underlying process.
2. Capture reference frames of key views (hero chase or establishing view, interior or cockpit view, close-up detail view).
3. Generate cohesive visual reference sheets (environment lighting and palette, hero subject turnaround, material cues) using Grok Imagine or local image tools before writing modeling code.

## Phase 2: Headless Blender Procedural Asset Pipeline
1. Create a reproducible `pipeline/` folder of headless Blender 5.x Python scripts (`blender --background --python ...`) rather than hand-coding crude geometric primitives in the browser.
2. Model the hero subject with real geometry, UV-mapped decals and plates, articulated moving parts, and an interior if a first-person or cockpit camera is included.
3. Model modular scenery assets (foliage variants, terrain rocks, props) and export optimized `.glb` files into `public/assets/` alongside a `MANIFEST.json`.
4. Render headless verification stills from multiple angles (hero 3/4, interior, scenery lineup) and inspect them before starting the browser engine.

## Phase 3: Real-Time Three.js WebGL2 Engine
1. Build with TypeScript and Vite using Three.js WebGL2.
2. Use a fixed-timestep physics loop, instanced scenery for dense environments, custom shaders where surface realism matters (such as wet roads, puddles, or terrain blending), particles, and lightweight post-processing.
3. Synthesize procedural audio with Web Audio (`AudioWorklet` with a clean fallback) when zero external audio files are needed, and keep audio unlocked cleanly on first user gesture.
4. Provide multiple camera views (such as chase, cockpit/interior, and hood/detail) plus a `?auto=1` AI or attract mode for instant demos and automated visual checks.

## Phase 4: Desktop and Mobile Touch Controls
1. Support full keyboard controls on desktop while keeping the desktop HUD uncluttered.
2. Automatically display responsive multi-touch controls on touch or coarse-pointer devices (`(pointer: coarse)` / `maxTouchPoints > 0`):
   - Left thumb zone: directional steering or movement pads with generous hit targets and clear active states.
   - Right thumb zone: throttle/action and brake/secondary buttons (plus drift, handbrake, or boost if supported).
   - Tappable HUD controls for camera switching, sound mute/unmute, and stage restart that never overlap pace notes, timers, or gauges in landscape or portrait.
3. Handle multi-touch with `PointerEvent` (`pointerId` tracking, `setPointerCapture`, and cleanup on `pointerup`, `pointercancel`, and `lostpointercapture`) so players can steer and accelerate simultaneously without stuck inputs.
4. Configure mobile Safari and Chrome cleanly: `viewport-fit=cover`, `env(safe-area-inset-*)` padding, `touch-action: none`, `user-select: none`, and `AudioContext.resume()` on the first tap of the start overlay.

## Phase 5: Visual and Interactive Verification
1. Verify `npm run build` passes with zero TypeScript or bundler errors.
2. Run headless browser checks on both desktop and mobile viewports (landscape and portrait with touch emulation):
   - Confirm HTTP 200 for the app bundle and every `.glb` asset.
   - Confirm start overlay dismissal via keyboard and touch tap, camera cycling, and car/player movement under touch input.
   - Inspect screenshots side by side against the benchmark for mirrored decals, camera framing, HUD collisions, and visual fidelity.
3. Run a focused fix pass for every visual or interaction defect before publishing.

## Phase 6: Ship Cleanly
1. Commit to a feature branch and open a draft pull request rather than pushing directly to `main` or merging unreviewed code.
2. Deploy static browser demos to a live hosting URL (such as Netlify) and verify HTTP 200 on the deployed page and all `.glb` assets.
3. Share live links, key screenshots, local run instructions, and plain disclosure of anything not yet verified by hand or ear.
