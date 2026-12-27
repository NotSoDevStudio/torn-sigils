# Torn Sigils

> *I woke inside a book that isn't mine. Every card I read tears apart—and the ink is running low.*

**Torn Sigils** is a **first-person eldritch scrapbook visual-novel card battler** built with **Godot 4.7.2** (`GL Compatibility`) for Android. Across **3 complete Stages (10 encounters, 3 two-phase bosses)**, I fight hand-cut paper nightmares using torn Sigil cards—discovering every rule organically through the story and my journal, voiced by **Gemini TTS (`Gacrux`)**.

---

## Download (Android APK)

- **Latest Release:** [`v0.3.1-alpha`](https://github.com/NotSoDevStudio/torn-sigils/releases/tag/v0.3.1-alpha)
- **Direct APK Download (v0.3.1):** [`torn_sigils_v0.3.1_debug.apk`](https://github.com/NotSoDevStudio/torn-sigils/raw/apk-releases/releases/v0.3.1-alpha/torn_sigils_v0.3.1_debug.apk) (`arm64-v8a` · Android 7.0+ / API 24+)

> **Installing:** Tap the link on your Android phone, allow *Install unknown apps* if prompted, and play in landscape mode. Upgrades cleanly over `v0.3.0-alpha` (`versionCode 5`). Offline-only (`android.permission.VIBRATE` only).

---

## Screenshots (v0.3.0)

| Title Screen | Prologue (First-Person VN) |
| :---: | :---: |
| ![Title Screen](docs/screenshots/01_title.png) | ![Prologue VN](docs/screenshots/02_vn_intro.png) |

| Battle I-1 (Story-Taught, No Guide Clutter) | Stage II: Wax Kennels |
| :---: | :---: |
| ![Battle I-1](docs/screenshots/03_battle_margin_choir.png) | ![Stage II Battle](docs/screenshots/07_stage2_wax_kennels.png) |

| Stage III Final Boss: The Open Spine | Between Pages (Sanctuary Choices) |
| :---: | :---: |
| ![Final Boss](docs/screenshots/08_final_boss_open_spine.png) | ![Between Pages](docs/screenshots/05_between_pages.png) |

---

## What's New in `v0.3.1-alpha`

- **Upgraded Female Protagonist & Stage II/III Cutout Art:** Replaced 5 existing sprites and added a dedicated Stage II Boss Phase II cutout (`boss_crimson_binder_p2.png` — *The Unstitched Loom*), all with matched `#F0EACA` cream die-cut borders and clean RGBA alpha channels:
  - `player_cutout.png` — redesigned female Bound Traveler (`363×614`)
  - `boss_crimson_binder.png` / `boss_crimson_binder_p2.png` — Stage II Boss Phase I (`463×615`) & new Phase II (`491×632`)
  - `enemy_eye_lantern.png` — Stage III Eye-Lantern (`205×536`)
  - `boss_hollow_watcher.png` / `boss_hollow_watcher_p2.png` — Stage III Final Boss Phase I (`457×615`) & Phase II (`476×629`)
- **Bleed-Triggered Phase II Fix:** Boss Phase II SFX, flash, shake, particles, and *Phase II* banner now also fire when end-of-turn Bleed pushes a boss below 50% HP.
- **UI Consistency:** Renamed the Result screen button from `LORE CODEX` to **`JOURNAL`** to match the Title screen and Battle HUD.

---

## What's New in `v0.3.0-alpha`

- **Complete First-Person Story Rewrite:** Natural, mature, weary first-person (*"I"*) writing across the entire 3-Stage campaign, boss Phase II lines, Journal entries, and dual-choice epilogue. No more stiff third-person exposition or all-knowing quips.
- **No `GUIDE` Button or Tutorial Popup:** Removed the `GUIDE` button and auto-opening modal completely. Mechanics (**Ink**, **Ward**, **Might**, **Clarity/Dread/Frayed**, **Bleed**, **Exposed**, **Enemy Intent**, **Shredded vs. Stage Ash**) are now learned naturally through the story and subtle tappable seal/card `?` recalls.
- **12 Newly Recorded `Gacrux` Voice Lines (~162s):** Re-synthesized every main-character line using **`gemini-3.8-flash-lite-tts`** (voice **`Gacrux`**), matching the calm, weary first-person tone.
- **Cohesive Journal Framing:** Renamed `CODEX` → **`JOURNAL`** across the Title Screen and Battle HUD.

---

## Features

- **3 Complete Stages (10 Encounters, 3 Two-Phase Bosses, Dual Endings):**
  - Stage I: *Paper Moth*, *Ink Scribe & Bell-Tongued Scrap*, *Waxbound Warden*, **Archivist of Ash → The Unbound Folio**
  - Stage II: *Needle Imp*, *Envelope Hound*, **The Crimson Binder → The Unstitched Loom**
  - Stage III: *Eye-Lantern*, **The Hollow Watcher → The Open Spine**
- **18 Handcrafted Sigil Cards** across Attack, Defense, Support, and Stage-burning Elder Rituals.
- **Wear & Exhaustion Combat:** Level-torn **Shredded** cards, stage-torn **Stage Ash** Elder Rituals, *Thread & Needle* mending, Sanctuary stitching, Bleed, Exposed, Might, Ward, Clarity/Frayed, and telegraphed intents.
- **Redesigned Handmade Linocut Art & Game Feel:** Hand-stamped cardstock protagonist cutout, woodcut bosses/enemies, hitstop, screen shake, `CPUParticles2D` paper-tear bursts, floating numbers, procedural SFX, and toggleable Android haptics.

---

## Building from Source

```bash
# Godot 4.7.2 + Android SDK + JDK 17/21 required
godot --headless --path . --import
mkdir -p build
godot --headless --path . --export-debug "Android" build/torn_sigils_v0.3.1_debug.apk
```

## License
MIT
