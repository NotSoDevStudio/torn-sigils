# Torn Sigils

> *Three Elder Authors. Ten encounters. One blank page. Master Ward, Might & Clarity—before your Folio tears to Ash.*

**Torn Sigils** is an **eldritch scrapbook visual-novel card battler** built with **Godot 4.7.2** (`GL Compatibility`) for Android. Play as a hand-inked **Bound Traveler** trapped inside *The Fold*, fighting paper-cutout nightmares across **3 complete Stages** using stolen Sigil Cards that physically tear apart when cast.

---

## Download (Android APK)

- **Latest Release:** [`v0.2.1-alpha`](https://github.com/NotSoDevStudio/torn-sigils/releases/tag/v0.2.1-alpha)
- **Direct APK Download (v0.2.1 — Voiced):** [`torn_sigils_v0.2.1_debug.apk`](https://github.com/NotSoDevStudio/torn-sigils/raw/apk-releases/releases/v0.2.1-alpha/torn_sigils_v0.2.1_debug.apk) (`36 MB` · `arm64-v8a` · Android 7.0+ / API 24+)

> **Installing:** Tap the link on your Android phone, allow *Install unknown apps* if prompted, and play in landscape mode. Upgrades cleanly over `v0.2.0-alpha` (`versionCode 3`). Offline-only (`android.permission.VIBRATE` only).

---

## Screenshots (v0.2.0)

| Title Screen (Redesigned Protagonist) | Field Guide / Tutorial |
| :---: | :---: |
| ![Title Screen](docs/screenshots/01_title.png) | ![Field Guide](docs/screenshots/06_field_guide.png) |

| Stage II: Wax Kennels (Hound & Needle Imp) | Stage III Final Boss: The Open Spine |
| :---: | :---: |
| ![Stage II Battle](docs/screenshots/07_stage2_wax_kennels.png) | ![Final Boss](docs/screenshots/08_final_boss_open_spine.png) |

| Prologue (Visual Novel) | Between Pages (Sanctuary Choices) |
| :---: | :---: |
| ![Prologue VN](docs/screenshots/02_vn_intro.png) | ![Between Pages](docs/screenshots/05_between_pages.png) |

---

## What's New in `v0.2.0-alpha`

- **Full 3-Stage Campaign (10 Encounters, 3 Two-Phase Bosses, Dual Endings):**
  - **Stage I — *The Pale Scribe's Wing*:** Paper Moth (`I-1`), Ink Scribe & Bell-Tongued Scrap (`I-2`), Waxbound Warden Elite (`I-3`), **Archivist of Ash → The Unbound Folio** (`I-BOSS`).
  - **Stage II — *The Crimson Binder's Loom*:** Needle Imp & Paper Moth (`II-1`), Envelope Hound & Needle Imp (`II-2`), **The Crimson Binder → The Unstitched Loom** (`II-BOSS`).
  - **Stage III — *The Hollow Watcher's Spine*:** Eye-Lantern & Bell-Tongued Scrap (`III-1`), Envelope Hound & Waxbound Warden (`III-2`), **The Hollow Watcher → The Open Spine** (`III-BOSS`).
  - **Stage Select** buttons (`Stage I`–`III`) unlock on the Title Screen as you progress!
- **Clearer Onboarding & Player Readability:**
  - **Auto-launching 3-page Field Guide** on your first fight (and anytime via **`GUIDE`** button) explaining **Ink**, **Ward**, **Might**, **Clarity/Dread/Frayed**, **Bleed**, **Exposed**, **Enemy Intents**, and **Shredded vs. Stage Ash**.
  - **Tappable tooltips** on `HP`, `CLARITY`, `WARD`, `MIGHT`, `BLEED`, `INK`, and enemy **Intent Badges**.
  - **Inline Live Action Feed** in the top bar reporting blocks, Bleed ticks, Dread drains, and casts in plain English.
  - **Plain-English card descriptions** (e.g., *Gain 9 Ward (blocks 9 dmg)*, *+2 Might (+atk dmg)*).
- **Tougher Rebalanced Difficulty:** Tighter starting stats (`44 HP`, `10 Clarity`), stronger enemies with **player-afflicting `Bleed`**, new *Binding Salve* & *Needle Volley* cards (18 total Sigils!), and tuned bosses that punish ignoring Ward/Clarity.
- **Redesigned Handmade Linocut Art:** New charming hand-stamped protagonist cutout (*Bound Traveler* with spectacles, red scarf, twine scrapbook, and dip pen), plus Stage II (*Needle Imp*, *Envelope Hound*, *Crimson Binder*) and Stage III (*Eye-Lantern*, *Hollow Watcher*) woodcut paper cutouts.
- **Full Main-Character Voice Acting (`v0.2.1-alpha`):** All 12 *Bound Traveler* story lines (~107 seconds total) synthesized via **Gemini TTS (`gemini-3.8-flash-tts`, voice `Puck`)** with emotional delivery tags, packed directly in `assets/voice/` and toggled by the `SFX` button.

---

## Building from Source

```bash
# Godot 4.7.2 + Android SDK + JDK 17/21 required
godot --headless --path . --import
mkdir -p build
godot --headless --path . --export-debug "Android" build/torn_sigils_v0.2.0_debug.apk
```

## License
MIT
