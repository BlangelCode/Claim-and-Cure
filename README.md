# Claim-Cure

Short *Papers, Please*-inspired prebunking game for **HackTheCure** (Track: *Health Education & Misinformation*). Players review incoming health claims from TikTok trends and family messaging chains, consult a desk rulebook, and drag physical-style **Approve** or **Block** stamp objects onto the stamp zone to shape daily public trust, community health, and the news wall.

## Development Rules & Provenance
- Built from scratch starting after HackTheCure opened (December 27, 2026) for submission by January 2, 2027 (judging January 3, 2027).
- Engine: **Godot 4 (GDScript)** exported to **HTML5/Web** for itch.io.
- Primary language: **English** (optional Spanish toggle only if schedule allows).
- No backend or external APIs; all cases and UI state run client-side.

## Core Mechanics
- **2 Stamps (Drag & Drop + fallback input):** Drag the green **Approve** or red **Block** stamper to `SELLO`, or focus/select a stamper and activate `SELLO` with Enter/Space.
- **2-Day Structure:**
  - **Day 1:** Viral TikTok health trends and supplement claims.
  - **Day 2:** Intergenerational / older-adult chain myths that spill over to younger audiences.
- **Desk Rulebook (`LIBRO`):** Click the closed cover to open a two-page reference spread on the left side of the desk. Its *Tactics*, *Red Flags*, *Health Checks*, and *Sources* tabs remain available while the stampers stay visible on the right; use **CLOSE** to fold it back.
- **Immediate Feedback & News Wall:** Every stamp triggers a short verdict, tactic tag, and source note; end-of-day summaries update trust, health, and headlines.

## Visual Pipeline (In Progress)
- Character portraits: `96x96` pixel art (`NEAREST` filtering) with 2–3 frame expression reactions.
- Layout: Upper inspection window (stamp zone at left, a head-and-torso character, and a large dialogue panel) + lower desk (open/closed rulebook at left and physical-style stampers at right), following the supplied sketch.
- Asset licensing: Original pixel/hand-drawn art plus verified free/CC0 assets tracked in `assets_licenses.txt`.

## Evidence & Disclaimer
- Grounded in inoculation / prebunking principles and public health references (**WHO**, **CDC**, **MedlinePlus**), logged in `docs/sources.md` (exact URLs added during verification).
- Educational game only; not medical advice, diagnosis, or treatment.

## Repository Layout
- `cases.json` — Case definitions, tactics, impacts, and source labels.
- `docs/sources.md` — Verified WHO/CDC/MedlinePlus references.
- `assets_licenses.txt` — Provenance and license log for external assets.
- `scenes/` & `scripts/` — Godot 4 GDScript scenes and UI controllers.

## Playable Prototype
- Open this folder in **Godot 4.8** and run the project. The title screen starts the two-day desk game.
- The reference viewport and initial desktop window are 1100×736 in landscape. The desktop window enforces that minimum so the full desk is not cropped; other aspect ratios preserve the complete composition.
- Resolve each claim by dragging an **Approve** or **Block** stamper to `SELLO`, or focus/select a stamper and activate `SELLO` with a click, Enter, or Space.
- Each day contains six cases. Correct choices improve `trust` and `health`; incorrect choices reduce them. Both metrics start at 50 and stay within 0–100.
- After each decision, review the explanation, tactic, and source. Click `LIBRO` to open its full spread, then close it whenever you want; the stampers remain on-screen. Daily and final reports include the news wall.
- Edit the root `cases.json` to change the case order or content. Each entry includes a `source_urls` list; keep it aligned with `docs/sources.md`.
- The character head-and-torso silhouette and desk elements are replaceable scene-based placeholders, not final pixel art.
- Static interface trees are editable `.tscn` files in `scenes/` and `scenes/components/`; scripts handle game state, case data, and interaction signals.

For a web build, add a **Web** export preset in Godot's Export dialog, export the project, and test the resulting page in a browser before uploading it to itch.io. No backend or network API is required by the game.

**Educational game only. This is not medical advice, diagnosis, or treatment.** Recheck guidance and URLs before public release; see `docs/sources.md`.
