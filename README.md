# Torn Sigils

> *I woke inside a book that isn't mine. Every card I read tears apart—and the ink is running low.*

**Torn Sigils** is a **first-person eldritch scrapbook visual-novel card battler** built with **Godot 4.7.2** (`GL Compatibility`) for Android. Across **3 complete Stages (10 encounters, 3 two-phase bosses)**, I fight hand-cut paper nightmares using torn Sigil cards—discovering every rule organically through the story and my journal, voiced by **Gemini TTS (`Gacrux`)**.

---

## Download (Android APK)

- **Latest Release:** [`v0.3.0-alpha`](https://github.com/NotSoDevStudio/torn-sigils/releases/tag/v0.3.0-alpha)
- **Direct APK Download (v0.3.0):** [`torn_sigils_v0.3.0_debug.apk`](https://github.com/NotSoDevStudio/torn-sigils/raw/apk-releases/releases/v0.3.0-alpha/torn_sigils_v0.3.0_debug.apk) (`37 MB` · `arm64-v8a` · Android 7.0+ / API 24+)

> **Installing:** Tap the link on your Android phone, allow *Install unknown apps* if prompted, and play in landscape mode. Upgrades cleanly over `v0.2.1-alpha` (`versionCode 4`). Offline-only (`android.permission.VIBRATE` only).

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
godot --headless --path . --export-debug "Android" build/torn_sigils_v0.3.0_debug.apk
```

## License
MIT
