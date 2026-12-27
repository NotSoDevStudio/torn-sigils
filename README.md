# Torn Sigils

> *Trapped inside The Fold, blades turn to ash. Only stolen Sigil Cards can wound elder things—and every card you cast tears away.*

**Torn Sigils** is an **eldritch scrapbook visual-novel card battler** built with **Godot 4.7.2** (`GL Compatibility`) for Android. Featuring hand-cut vintage paper-cutout characters, warm sepia newsprint collage aesthetics, branching story choices, deep lore around the origin of the cards, and a **Wear & Exhaustion** combat system where played Sigils literally tear apart.

---

## Download (Android APK)

- **Latest Release:** [`v0.1.0-alpha`](https://github.com/NotSoDevStudio/torn-sigils/releases/tag/v0.1.0-alpha)
- **Direct APK Download:** [`torn_sigils_debug.apk`](https://github.com/NotSoDevStudio/torn-sigils/raw/apk-releases/releases/v0.1.0-alpha/torn_sigils_debug.apk) (`33.5 MB` · `arm64-v8a` · Android 7.0+ / API 24+)

> **Note:** This is a debug-signed sideload build (`com.tornsigils.game`, v2/v3 APK signature). On Android, enable *Install unknown apps* for your browser or file manager when installing. No internet permission is requested — only `android.permission.VIBRATE` for optional haptic feedback.

---

## Screenshots

| Title Screen | Prologue (Visual Novel) |
| :---: | :---: |
| ![Title Screen](docs/screenshots/01_title.png) | ![Prologue VN](docs/screenshots/02_vn_intro.png) |

| Level I-2: The Margin Choir | Boss Phase II: The Unbound Folio |
| :---: | :---: |
| ![Battle Level I-2](docs/screenshots/03_battle_margin_choir.png) | ![Boss Phase II](docs/screenshots/04_boss_unbound_folio.png) |

| Between Pages (Sanctuary Choices) |
| :---: |
| ![Between Pages](docs/screenshots/05_between_pages.png) |

---

## Features (Stage I Vertical Slice)

- **Eldritch Scrapbook Art Style:** Aged sepia newsprint spreads, dried crimson wax seals, antique brass & spectral teal accents, masking-tape framing, and animated paper-cutout characters with soft drop shadows.
- **Visual Novel & Deep Lore Codex:** Branching prologue choice, inter-level narrative beats, Boss confrontation, epilogue, and a 7-entry **Lore Codex** chronicling *The Fold* and the three Elder Authors (*The Pale Scribe*, *The Crimson Binder*, *The Hollow Watcher*). Tap **`?`** on any card mid-battle to inspect its origin dossier.
- **Wear & Exhaustion Mechanic:**
  - **Shredded (Level Tear):** Standard Sigils rip away when played and cannot be redrawn for the rest of the encounter—unless stitched back with *Thread & Needle*.
  - **Stage Ash (Stage Tear):** Potent gold-sealed Elder Rituals (*Sever the Page*, *Author's Oath*) burn to Ash for the **entire Stage** unless repaired at a between-level Sanctuary.
  - **Reusable Fallback:** *Scrap Scratch* never tears, preventing soft-locks while rewarding tactical rotation.
- **16 Handcrafted Sigil Cards:** Split across **Attack** (Crimson), **Defense** (Brass), **Support** (Spectral Teal), and **Ritual / Elder** (Gold).
- **Tactical Combat Core:**
  - **Ink** energy per turn (`3/3` base), telegraphed enemy **Intent** badges, **Ward** (block), **Bleed**, **Exposed** (+50% dmg taken), and **Might** (+dmg).
  - **Clarity & Dread:** Eldritch attacks drain Clarity. Reaching `0` makes you **Frayed** (+30% incoming damage & trembling cutout).
- **4 Encounters Ending in a 2-Phase Boss:**
  1. `I-1` — *The Torn Threshold*: **Paper Moth**
  2. `I-2` — *The Margin Choir*: **Ink Scribe** & **Bell-Tongued Scrap**
  3. `I-3` — *The Waxbound Vault*: **Waxbound Warden** (Elite)
  4. `I-BOSS` — *The Archivist's Desk*: **Archivist of Ash** → transforms at ≤50% HP into **The Unbound Folio**
- **Game Feel & Android UX:** Hitstop freeze-frames, damped screen shake, `CPUParticles2D` paper-tear & ink bursts, floating combat pop-up numbers, synthesized procedural SFX (`AudioStreamWAV`), toggleable **Android haptic vibration**, safe-area insets for notches/cutouts, and hardware Back / Pause auto-save handling.

---

## Project Structure

```text
torn_sigils/
├── project.godot
├── export_presets.cfg               # Android arm64-v8a debug export preset
├── icon.png                         # Launcher & adaptive icon
├── scenes/main.tscn
├── assets/art/                      # Optimized sepia backgrounds & alpha-masked cutouts
├── docs/screenshots/                # Rendered Godot 4.7.2 screenshots
└── scripts/
    ├── main.gd                      # Scene router, safe areas, Android back/pause hooks
    ├── autoload/
    │   ├── audio_manager.gd         # Procedural SFX synthesis (paper rip, thump, chime, bell)
    │   └── save_manager.gd          # user:// save data (settings, lore unlocks, card discoveries)
    ├── core/
    │   ├── combat_state.gd          # Decoupled headless-testable combat state machine
    │   ├── juice.gd                 # Haptics, hitstop, CPUParticles2D bursts, pop-ups
    │   └── scrapbook_style.gd       # Palette & StyleBoxFlat paper/wax-seal helpers
    ├── data/
    │   ├── game_database.gd         # 16 cards, 5 enemies, boss Phase 2, Stage I levels
    │   └── story_data.gd            # VN scenes, branching choices, 7 Lore Codex entries
    └── ui/
        ├── title_screen.gd
        ├── vn_screen.gd
        ├── battle_screen.gd
        ├── card_widget.gd
        ├── enemy_cutout_widget.gd
        ├── camp_choice_screen.gd
        ├── codex_modal.gd
        └── result_screen.gd
```

---

## Building from Source

### Requirements
- **Godot 4.7.2** (`standard` build) + matching **4.7.2 Export Templates**
- **OpenJDK 17** (or 21) and **Android SDK** (`platform-tools`, `build-tools`, `platforms;android-36`)
- Debug keystore configured in Godot's *Editor Settings → Export → Android*

### Run & Export Headlessly
```bash
# 1. Import assets
godot --headless --path . --import

# 2. Export Android debug APK
mkdir -p build
godot --headless --path . --export-debug "Android" build/torn_sigils_debug.apk
```

---

## Roadmap Ideas
- Stage II & Stage III with new Elder Author bosses and cutout ensembles
- Additional branching story paths and persistent cross-stage Folio Deck
- Optional ambient soundtrack loop & richer card-flip / tear shaders
- Release signing workflow via GitHub Actions

## License
MIT — feel free to learn from, fork, and build upon the code and structure.
