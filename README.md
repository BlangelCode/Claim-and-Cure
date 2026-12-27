# Claim-Cure

Short *Papers, Please*-inspired prebunking game for **HackTheCure** (Track: *Health Education & Misinformation*). Players review incoming health claims from TikTok trends and family messaging chains, consult a tabbed desk rulebook, and drag **Approve** or **Block** stamps onto the stamp zone to shape daily public trust, community health, and the news wall.

## Development Rules & Provenance
- Built from scratch starting after HackTheCure opened (December 27, 2026) for submission by January 2, 2027 (judging January 3, 2027).
- Engine: **Godot 4 (GDScript)** exported to **HTML5/Web** for itch.io.
- Primary language: **English** (optional Spanish toggle only if schedule allows).
- No backend or external APIs; all cases and UI state run client-side.

## Core Mechanics
- **2 Stamps (Drag & Drop + fallback input):** Drag the **Approve** (green) or **Block** (red) stamp to the desk stamp zone (`SELLO`) to resolve each case.
- **2-Day Structure:**
  - **Day 1:** Viral TikTok health trends and supplement claims.
  - **Day 2:** Intergenerational / older-adult chain myths that spill over to younger audiences.
- **Desk Rulebook (`LIBRO`):** Tabbed reference covering *Tactics*, *Red Flags*, *Health Checks*, and *Sources*.
- **Immediate Feedback & News Wall:** Every stamp triggers a short verdict, tactic tag, and source note; end-of-day summaries update trust, health, and headlines.

## Visual Pipeline (In Progress)
- Character portraits: `96x96` pixel art (`NEAREST` filtering) with 2–3 frame expression reactions.
- Layout: Upper inspection window (stamp zone, character, speech bubble) + lower desk (tabbed rulebook + Approve/Block stamps).
- Asset licensing: Original pixel/hand-drawn art plus verified free/CC0 assets tracked in `assets_licenses.txt`.

## Evidence & Disclaimer
- Grounded in inoculation / prebunking principles and public health references (**WHO**, **CDC**, **MedlinePlus**), logged in `docs/sources.md` (exact URLs added during verification).
- Educational game only; not medical advice, diagnosis, or treatment.

## Planned Repository Layout
- `data/cases.json` — Case definitions, tactics, impacts, and source labels.
- `docs/sources.md` — Verified WHO/CDC/MedlinePlus references.
- `assets_licenses.txt` — Provenance and license log for external assets.
- `scenes/` & `scripts/` — Godot 4 GDScript scenes and UI controllers.
