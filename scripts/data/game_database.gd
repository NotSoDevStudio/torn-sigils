class_name GameDatabase
extends RefCounted
## Full 3-Stage campaign (10 encounters, 3 unique 2-phase Bosses) and 18 plain-English Sigil cards.
## Wear tiers:
##   "LEVEL"    -> Shredded for the rest of this fight
##   "STAGE"    -> Burned to Stage Ash for the rest of this Stage (Elder Sigils!)
##   "REUSABLE" -> Weak fallback scrap that never tears

const CARDS: Dictionary = {
	# ---------------- ATTACK ----------------
	"quill_lance": {
		"id": "quill_lance",
		"name": "Quill Lance",
		"category": "ATTACK",
		"cost": 1,
		"target": "ENEMY",
		"wear": "LEVEL",
		"damage": 8,
		"hits": 1,
		"short_desc": "Deal 8 dmg.",
		"lore_author": "The Pale Scribe",
		"lore": "Before iron existed in the Fold, the Pale Scribe pierced silence with a goose-feather dipped in star-marrow. Every thrust writes a wound onto the target's margin—then splits the nib."
	},
	"paper_cut_flurry": {
		"id": "paper_cut_flurry",
		"name": "Paper Cut Flurry",
		"category": "ATTACK",
		"cost": 1,
		"target": "ENEMY",
		"wear": "LEVEL",
		"damage": 3,
		"hits": 3,
		"short_desc": "Deal 3 dmg × 3.\n(Scales ×3 w/ Might!)",
		"lore_author": "The Fold's Winds",
		"lore": "Three jagged slips flickered from an unbound thesis and bled a hound of ash dry. Weak alone—deadly when sharpened with Might."
	},
	"crimson_slash": {
		"id": "crimson_slash",
		"name": "Crimson Slash",
		"category": "ATTACK",
		"cost": 2,
		"target": "ENEMY",
		"wear": "LEVEL",
		"damage": 12,
		"hits": 1,
		"bleed": 4,
		"short_desc": "Deal 12 dmg.\n4 Bleed (dmg/turn).",
		"lore_author": "The Crimson Binder",
		"lore": "Stained with sealing wax warmed over a dying candle. Cuts made in red ink never stop dripping until the chapter concludes."
	},
	"cross_out": {
		"id": "cross_out",
		"name": "Cross-Out",
		"category": "ATTACK",
		"cost": 1,
		"target": "ENEMY",
		"wear": "LEVEL",
		"damage": 5,
		"hits": 1,
		"exposed": 2,
		"short_desc": "Deal 5 dmg.\n2 Exposed (+50% dmg).",
		"lore_author": "The Archivist of Ash",
		"lore": "A single furious stroke through a creature's true name makes the world briefly forget why it should remain intact."
	},
	"margin_rend": {
		"id": "margin_rend",
		"name": "Margin Rend",
		"category": "ATTACK",
		"cost": 2,
		"target": "ALL_ENEMIES",
		"wear": "LEVEL",
		"damage": 11,
		"hits": 1,
		"short_desc": "Deal 11 dmg to\nALL enemies.",
		"lore_author": "The Hollow Watcher",
		"lore": "When an elder being drags its nail across the seam between two pages, every cutout sharing the spread feels the tear."
	},
	"needle_volley": {
		"id": "needle_volley",
		"name": "Needle Volley",
		"category": "ATTACK",
		"cost": 2,
		"target": "ALL_ENEMIES",
		"wear": "LEVEL",
		"damage": 6,
		"hits": 1,
		"bleed": 3,
		"short_desc": "6 dmg + 3 Bleed\nto ALL enemies.",
		"lore_author": "The Crimson Binder",
		"lore": "A handful of rusted sewing pins flicked across the ledger—pinning enemies in place while crimson thread unravels them."
	},
	"scrap_scratch": {
		"id": "scrap_scratch",
		"name": "Scrap Scratch",
		"category": "ATTACK",
		"cost": 1,
		"target": "ENEMY",
		"wear": "REUSABLE",
		"damage": 3,
		"hits": 1,
		"short_desc": "Deal 3 dmg.\nNever tears.",
		"lore_author": "The Bound Traveler",
		"lore": "Not a true sigil—just a dog-eared scrap you keep folding back together. Weak, yet it never runs out."
	},

	# ---------------- DEFENSE ----------------
	"wax_ward": {
		"id": "wax_ward",
		"name": "Wax Ward",
		"category": "DEFENSE",
		"cost": 1,
		"target": "SELF",
		"wear": "LEVEL",
		"ward": 9,
		"short_desc": "Gain 9 Ward\n(blocks 9 dmg).",
		"lore_author": "The Crimson Binder",
		"lore": "Dripped crimson seals harden faster than bronze when pressed against a whispered promise. Holds until your next turn."
	},
	"folded_bastion": {
		"id": "folded_bastion",
		"name": "Folded Bastion",
		"category": "DEFENSE",
		"cost": 2,
		"target": "SELF",
		"wear": "LEVEL",
		"ward": 17,
		"clarity": 2,
		"short_desc": "Gain 17 Ward.\n+2 Clarity (sanity).",
		"lore_author": "The Pale Scribe",
		"lore": "Origami walls stacked nine creases thick. Within its paper geometry, monstrous eyes slide right past you."
	},
	"lead_margin": {
		"id": "lead_margin",
		"name": "Lead Margin",
		"category": "DEFENSE",
		"cost": 1,
		"target": "SELF",
		"wear": "LEVEL",
		"ward": 6,
		"draw": 1,
		"short_desc": "Gain 6 Ward.\nDraw 1 card.",
		"lore_author": "The Archivist of Ash",
		"lore": "A narrow ruled line keeps nightmares out of the gutter. Leave enough margin and there is always room to draft an escape."
	},
	"iron_bookmark": {
		"id": "iron_bookmark",
		"name": "Iron Bookmark",
		"category": "DEFENSE",
		"cost": 1,
		"target": "ENEMY",
		"wear": "LEVEL",
		"ward": 7,
		"exposed": 2,
		"short_desc": "Gain 7 Ward.\n2 Exposed (+50% dmg).",
		"lore_author": "The Crimson Binder",
		"lore": "Slipped firmly between an enemy's ribs to hold your place while marking where the next blow lands."
	},

	# ---------------- SUPPORT ----------------
	"ink_bottle": {
		"id": "ink_bottle",
		"name": "Ink Bottle",
		"category": "SUPPORT",
		"cost": 0,
		"target": "SELF",
		"wear": "LEVEL",
		"ink_gain": 2,
		"draw": 1,
		"short_desc": "+2 Ink (energy).\nDraw 1 card.",
		"lore_author": "The Pale Scribe",
		"lore": "A corked thumb-vial of teal pigment drawn from beneath the Fold's floorboards. Smash the neck to act twice as fast."
	},
	"thread_and_needle": {
		"id": "thread_and_needle",
		"name": "Thread & Needle",
		"category": "SUPPORT",
		"cost": 1,
		"target": "SELF",
		"wear": "LEVEL",
		"ward": 5,
		"mend_level": 1,
		"short_desc": "5 Ward.\nMend 1 Torn card.",
		"lore_author": "The Crimson Binder",
		"lore": "Only the Binder dared stitch torn sigils back into service. The seam stays crooked, yet a mended card bites twice."
	},
	"lantern_sketch": {
		"id": "lantern_sketch",
		"name": "Lantern Sketch",
		"category": "SUPPORT",
		"cost": 1,
		"target": "SELF",
		"wear": "LEVEL",
		"clarity": 4,
		"might": 2,
		"short_desc": "+4 Clarity (sanity).\n+2 Might (+atk dmg).",
		"lore_author": "The Hollow Watcher",
		"lore": "Draw a flame sharply enough and the Fold forgets it is dark. Steadied eyes strike harder through illusions."
	},
	"scribes_whisper": {
		"id": "scribes_whisper",
		"name": "Scribe's Whisper",
		"category": "SUPPORT",
		"cost": 1,
		"target": "ENEMY",
		"wear": "LEVEL",
		"bleed": 3,
		"exposed": 2,
		"draw": 1,
		"short_desc": "3 Bleed, 2 Exposed.\nDraw 1 card.",
		"lore_author": "The Pale Scribe",
		"lore": "Read aloud a footnoted curse from the elder index. Even silent things begin to peel apart."
	},
	"binding_salve": {
		"id": "binding_salve",
		"name": "Binding Salve",
		"category": "SUPPORT",
		"cost": 1,
		"target": "SELF",
		"wear": "LEVEL",
		"heal": 7,
		"cleanse_bleed": true,
		"short_desc": "Heal 7 HP.\nCure your Bleed.",
		"lore_author": "The Pale Scribe",
		"lore": "Warm flour paste mixed with crushed wax. Stops ink-bleeding cuts before your page grows thin."
	},

	# ---------------- RITUAL / ELDER (STAGE-TORN!) ----------------
	"sever_the_page": {
		"id": "sever_the_page",
		"name": "Sever the Page",
		"category": "RITUAL",
		"cost": 2,
		"target": "ENEMY",
		"wear": "STAGE",
		"damage": 28,
		"hits": 1,
		"bleed": 4,
		"short_desc": "28 dmg + 4 Bleed.\n[BURNS FOR STAGE]",
		"lore_author": "The Hollow Watcher",
		"lore": "An Elder Sigil torn from the spine of the First Book. Once ripped, its dust lingers in Stage Ash until stitched at a sanctuary."
	},
	"first_authors_oath": {
		"id": "first_authors_oath",
		"name": "Author's Oath",
		"category": "RITUAL",
		"cost": 1,
		"target": "SELF",
		"wear": "STAGE",
		"ward": 16,
		"heal": 10,
		"clarity": 4,
		"might": 3,
		"short_desc": "+16 Ward, +10 HP,\n+4 Clarity, +3 Might.\n[BURNS FOR STAGE]",
		"lore_author": "The First Author",
		"lore": "A gold-leaf promise whispered before the sky became paper. Breaking its seal buys a miracle—once per Stage."
	}
}


const ENEMIES: Dictionary = {
	"paper_moth": {
		"id": "paper_moth",
		"name": "Paper Moth",
		"subtitle": "Fold-Winged Lurker",
		"texture": "res://assets/art/enemy_paper_moth.png",
		"max_hp": 38,
		"is_boss": false,
		"intents": [
			{"type": "ATTACK", "label": "Wingbeat", "value": 8, "hits": 1},
			{"type": "DREAD_ATK", "label": "Staring Pollen", "value": 6, "dread": 2, "hits": 1},
			{"type": "WARD_ATK", "label": "Fold Shield", "ward": 8, "value": 7, "hits": 1},
		]
	},
	"ink_scribe": {
		"id": "ink_scribe",
		"name": "Ink Scribe",
		"subtitle": "Margin Stalker",
		"texture": "res://assets/art/enemy_ink_scribe.png",
		"max_hp": 34,
		"is_boss": false,
		"intents": [
			{"type": "BLEED_ATK", "label": "Nib Gouge", "value": 7, "bleed": 2, "hits": 1},
			{"type": "WARD_BUFF", "label": "Fresh Draft", "ward": 9, "might": 2},
			{"type": "DREAD_ATK", "label": "Blot Curse", "value": 6, "dread": 2, "hits": 1},
		]
	},
	"bell_scrap": {
		"id": "bell_scrap",
		"name": "Bell-Tongued Scrap",
		"subtitle": "Hollow Chime",
		"texture": "res://assets/art/enemy_bell_scrap.png",
		"max_hp": 30,
		"is_boss": false,
		"intents": [
			{"type": "DREAD_ATK", "label": "Toll of Eyes", "value": 5, "dread": 3, "hits": 1},
			{"type": "ATTACK", "label": "Clapper Strike", "value": 6, "hits": 2},
			{"type": "WARD_ATK", "label": "Brass Echo", "ward": 8, "value": 6, "hits": 1},
		]
	},
	"wax_warden": {
		"id": "wax_warden",
		"name": "Waxbound Warden",
		"subtitle": "Elite Seal-Bearer",
		"texture": "res://assets/art/enemy_wax_warden.png",
		"max_hp": 68,
		"is_boss": false,
		"intents": [
			{"type": "WARD_BUFF", "label": "Sealed Decree", "ward": 14, "might": 2},
			{"type": "ATTACK", "label": "Stamp Mace", "value": 13, "hits": 1},
			{"type": "DREAD_ATK", "label": "Wax Verdict", "value": 9, "dread": 3, "hits": 1},
			{"type": "ATTACK", "label": "Double Seal", "value": 7, "hits": 2},
		]
	},
	"archivist_boss": {
		"id": "archivist_boss",
		"name": "Archivist of Ash",
		"subtitle": "Stage I Boss",
		"texture": "res://assets/art/boss_archivist_p1.png",
		"phase2_texture": "res://assets/art/boss_archivist_p2.png",
		"phase2_name": "The Unbound Folio",
		"phase2_subtitle": "Phase II — Torn Awake",
		"phase2_line": "\"You tear what you can't even read? Then look underneath the seam.\"",
		"max_hp": 110,
		"is_boss": true,
		"intents": [
			{"type": "ATTACK", "label": "Citation", "value": 11, "hits": 1},
			{"type": "DREAD_ATK", "label": "Redact Name", "value": 8, "dread": 3, "hits": 1},
			{"type": "WARD_BUFF", "label": "Ledger Wall", "ward": 16, "might": 2},
			{"type": "ATTACK", "label": "Two Footnotes", "value": 7, "hits": 2},
		],
		"phase2_intents": [
			{"type": "BLEED_ATK", "label": "Ink Deluge", "value": 8, "hits": 2, "bleed": 2},
			{"type": "DREAD_ATK", "label": "Gaze of Margins", "value": 11, "dread": 4, "hits": 1},
			{"type": "ATTACK", "label": "Unbound Tear", "value": 18, "hits": 1},
			{"type": "WARD_BUFF", "label": "Astrolabe Seal", "ward": 14, "might": 3},
		]
	},

	# ---------------- STAGE II: THE CRIMSON BINDER'S LOOM ----------------
	"needle_imp": {
		"id": "needle_imp",
		"name": "Needle Imp",
		"subtitle": "Tailor's Pest",
		"texture": "res://assets/art/enemy_needle_imp.png",
		"max_hp": 44,
		"is_boss": false,
		"intents": [
			{"type": "BLEED_ATK", "label": "Snip & Stitch", "value": 6, "hits": 2, "bleed": 2},
			{"type": "WARD_ATK", "label": "Pattern Guard", "ward": 8, "value": 7, "hits": 1},
			{"type": "BLEED_ATK", "label": "Thread Lash", "value": 9, "bleed": 3, "hits": 1},
		]
	},
	"wax_hound": {
		"id": "wax_hound",
		"name": "Envelope Hound",
		"subtitle": "Sealed Stalker",
		"texture": "res://assets/art/enemy_wax_hound.png",
		"max_hp": 54,
		"is_boss": false,
		"intents": [
			{"type": "ATTACK", "label": "Paper Bite", "value": 12, "hits": 1},
			{"type": "BLEED_ATK", "label": "Crease Tear", "value": 7, "hits": 2, "bleed": 2},
			{"type": "WARD_BUFF", "label": "Hot Wax Coat", "ward": 12, "might": 2},
		]
	},
	"crimson_binder_boss": {
		"id": "crimson_binder_boss",
		"name": "The Crimson Binder",
		"subtitle": "Stage II Boss",
		"texture": "res://assets/art/boss_crimson_binder.png",
		"phase2_texture": "res://assets/art/boss_crimson_binder_p2.png",
		"phase2_name": "The Unstitched Loom",
		"phase2_subtitle": "Phase II — Threads Snapped",
		"phase2_line": "\"No knot holds against an impatient blade. Very well—unravel, then.\"",
		"max_hp": 128,
		"is_boss": true,
		"intents": [
			{"type": "BLEED_ATK", "label": "Shear Snip", "value": 9, "hits": 1, "bleed": 3},
			{"type": "WARD_BUFF", "label": "Wax Corset", "ward": 18, "might": 2},
			{"type": "ATTACK", "label": "Twin Blades", "value": 8, "hits": 2},
			{"type": "DREAD_ATK", "label": "Stitched Mouth", "value": 10, "dread": 3, "hits": 1},
		],
		"phase2_intents": [
			{"type": "BLEED_ATK", "label": "Crimson Unravel", "value": 9, "hits": 2, "bleed": 3},
			{"type": "WARD_ATK", "label": "Seal Slam", "ward": 14, "value": 14, "hits": 1},
			{"type": "DREAD_ATK", "label": "Red Thread Hex", "value": 12, "dread": 4, "hits": 1},
			{"type": "ATTACK", "label": "Severing Shears", "value": 21, "hits": 1},
		]
	},

	# ---------------- STAGE III: THE HOLLOW WATCHER'S SPINE ----------------
	"eye_lantern": {
		"id": "eye_lantern",
		"name": "Eye-Lantern",
		"subtitle": "Hanging Witness",
		"texture": "res://assets/art/enemy_eye_lantern.png",
		"max_hp": 56,
		"is_boss": false,
		"intents": [
			{"type": "DREAD_ATK", "label": "Cold Gaze", "value": 8, "dread": 4, "hits": 1},
			{"type": "WARD_BUFF", "label": "Prism Flare", "ward": 12, "might": 2},
			{"type": "BLEED_ATK", "label": "Shattered Stub", "value": 7, "hits": 2, "bleed": 2},
		]
	},
	"hollow_watcher_boss": {
		"id": "hollow_watcher_boss",
		"name": "The Hollow Watcher",
		"subtitle": "Final Boss — Stage III",
		"texture": "res://assets/art/boss_hollow_watcher.png",
		"phase2_texture": "res://assets/art/boss_hollow_watcher_p2.png",
		"phase2_name": "The Open Spine",
		"phase2_subtitle": "Final Phase — All Eyes Open",
		"phase2_line": "\"Stop calling yourself the reader. You're only the ink on the glass.\"",
		"max_hp": 152,
		"is_boss": true,
		"intents": [
			{"type": "DREAD_ATK", "label": "Wide Stare", "value": 11, "dread": 4, "hits": 1},
			{"type": "WARD_BUFF", "label": "Solar Halo", "ward": 18, "might": 3},
			{"type": "BLEED_ATK", "label": "Spine Splinter", "value": 9, "hits": 2, "bleed": 2},
			{"type": "ATTACK", "label": "Final Margin", "value": 19, "hits": 1},
		],
		"phase2_intents": [
			{"type": "DREAD_ATK", "label": "Eclipse Blink", "value": 12, "dread": 5, "hits": 1},
			{"type": "BLEED_ATK", "label": "Torn Scripture", "value": 10, "hits": 2, "bleed": 3},
			{"type": "WARD_BUFF", "label": "Unblinking Ring", "ward": 16, "might": 4},
			{"type": "ATTACK", "label": "Unwrite Traveler", "value": 24, "hits": 1},
		]
	}
}


const LEVELS: Array = [
	# === STAGE I: THE PALE SCRIBE'S WING ===
	{
		"index": 0, "stage": 1, "code": "I-1", "title": "The Torn Threshold",
		"enemies": ["paper_moth"], "post_vn": "after_level_1",
		"camp_choices": [
			{"id": "add_crimson", "title": "Claim: Crimson Slash", "desc": "Add Crimson Slash (2 Ink, 12 dmg + 4 Bleed).", "card_id": "crimson_slash", "lore": "author_crimson"},
			{"id": "add_salve", "title": "Claim: Binding Salve", "desc": "Add Binding Salve (1 Ink, Heal 7 HP & cure Bleed) + heal 10 HP now.", "card_id": "binding_salve", "heal": 10, "lore": "origin_tear"},
			{"id": "add_bastion", "title": "Claim: Folded Bastion", "desc": "Add Folded Bastion (2 Ink, 17 Ward + 2 Clarity).", "card_id": "folded_bastion", "lore": "author_scribe"}
		]
	},
	{
		"index": 1, "stage": 1, "code": "I-2", "title": "The Margin Choir",
		"enemies": ["ink_scribe", "bell_scrap"], "post_vn": "after_level_2",
		"camp_choices": [
			{"id": "add_rend", "title": "Claim: Margin Rend", "desc": "Add Margin Rend (2 Ink, 11 dmg to ALL enemies).", "card_id": "margin_rend", "lore": "author_watcher"},
			{"id": "add_whisper", "title": "Claim: Scribe's Whisper", "desc": "Add Scribe's Whisper (1 Ink, 3 Bleed, 2 Exposed, Draw 1).", "card_id": "scribes_whisper", "lore": "author_scribe"},
			{"id": "stitch_1", "title": "Sanctuary Stitch", "desc": "Repair 2 Stage-torn Elder cards & restore 12 HP + 4 Clarity.", "stitch_stage": 2, "heal": 12, "clarity": 4, "lore": "origin_tear"}
		]
	},
	{
		"index": 2, "stage": 1, "code": "I-3", "title": "The Waxbound Vault",
		"enemies": ["wax_warden"], "post_vn": "before_boss_1",
		"camp_choices": [
			{"id": "stitch_all_1", "title": "Rebind the Spine", "desc": "Repair ALL Stage-torn cards & restore 14 HP + 5 Clarity.", "stitch_stage": 9, "heal": 14, "clarity": 5, "lore": "elder_oath"},
			{"id": "add_oath", "title": "Claim: Author's Oath", "desc": "Add Elder Ritual (+16 Ward, +10 HP, +4 Clarity, +3 Might) [STAGE].", "card_id": "first_authors_oath", "lore": "elder_oath"},
			{"id": "add_sever", "title": "Claim: Sever the Page", "desc": "Add Sever the Page (2 Ink, 28 dmg + 4 Bleed) [STAGE].", "card_id": "sever_the_page", "lore": "author_watcher"}
		]
	},
	{
		"index": 3, "stage": 1, "code": "I-BOSS", "title": "The Archivist's Desk",
		"enemies": ["archivist_boss"], "post_vn": "stage_1_clear",
		"camp_choices": [
			{"id": "s2_stitch", "title": "Rest Before Stage II", "desc": "Repair ALL Stage Ash cards, Heal 22 HP, +6 Clarity, +4 Max HP.", "stitch_stage": 9, "heal": 22, "clarity": 6, "max_hp": 4, "lore": "author_crimson"},
			{"id": "s2_volley", "title": "Claim: Needle Volley", "desc": "Add Needle Volley (2 Ink, 6 dmg + 3 Bleed to ALL) & Heal 14 HP.", "card_id": "needle_volley", "heal": 14, "lore": "author_crimson"},
			{"id": "s2_ink", "title": "Refill Vial (+1 Max Ink?)", "desc": "Repair 2 Ash cards, add Ink Bottle & Lantern Sketch. Heal 12 HP.", "stitch_stage": 2, "card_id": "ink_bottle", "extra_card": "lantern_sketch", "heal": 12, "lore": "author_scribe"}
		]
	},

	# === STAGE II: THE CRIMSON BINDER'S LOOM ===
	{
		"index": 4, "stage": 2, "code": "II-1", "title": "Pattern Floor",
		"enemies": ["needle_imp", "paper_moth"], "post_vn": "after_level_2_1",
		"camp_choices": [
			{"id": "s2_mend", "title": "Claim: Thread & Needle", "desc": "Add extra Thread & Needle (mend torn cards!) & restore 12 HP.", "card_id": "thread_and_needle", "heal": 12, "lore": "author_crimson"},
			{"id": "s2_salve", "title": "Claim: Binding Salve", "desc": "Add Binding Salve (Heal 7 + cure Bleed) & +3 Clarity.", "card_id": "binding_salve", "clarity": 3, "lore": "author_crimson"},
			{"id": "s2_slash", "title": "Claim: Crimson Slash", "desc": "Add Crimson Slash (12 dmg + 4 Bleed) & restore 8 HP.", "card_id": "crimson_slash", "heal": 8, "lore": "author_crimson"}
		]
	},
	{
		"index": 5, "stage": 2, "code": "II-2", "title": "The Wax Kennels",
		"enemies": ["wax_hound", "needle_imp"], "post_vn": "before_boss_2",
		"camp_choices": [
			{"id": "s2_boss_rest", "title": "Mend for the Binder", "desc": "Repair ALL Stage Ash cards, Heal 18 HP, +6 Clarity.", "stitch_stage": 9, "heal": 18, "clarity": 6, "lore": "author_crimson"},
			{"id": "s2_boss_bastion", "title": "Claim: Folded Bastion", "desc": "Add Folded Bastion (17 Ward + 2 Clarity) & Heal 12 HP.", "card_id": "folded_bastion", "heal": 12, "lore": "author_scribe"},
			{"id": "s2_boss_sever", "title": "Claim: Sever the Page", "desc": "Add Sever the Page (28 dmg + 4 Bleed) [STAGE] & Heal 8 HP.", "card_id": "sever_the_page", "heal": 8, "lore": "author_watcher"}
		]
	},
	{
		"index": 6, "stage": 2, "code": "II-BOSS", "title": "The Crimson Loom",
		"enemies": ["crimson_binder_boss"], "post_vn": "stage_2_clear",
		"camp_choices": [
			{"id": "s3_rest", "title": "Steel Your Clarity", "desc": "Repair ALL Ash cards, Heal 26 HP, +4 Max Clarity, restore full Clarity.", "stitch_stage": 9, "heal": 26, "max_clarity": 4, "clarity": 20, "lore": "author_watcher"},
			{"id": "s3_oath", "title": "Bind Author's Oath", "desc": "Add Author's Oath [STAGE], Repair ALL Ash, Heal 16 HP.", "stitch_stage": 9, "card_id": "first_authors_oath", "heal": 16, "lore": "elder_oath"},
			{"id": "s3_rend", "title": "Double Margin Rend", "desc": "Add Margin Rend (11 dmg ALL) + Ink Bottle, Heal 16 HP.", "card_id": "margin_rend", "extra_card": "ink_bottle", "heal": 16, "lore": "author_watcher"}
		]
	},

	# === STAGE III: THE HOLLOW WATCHER'S SPINE ===
	{
		"index": 7, "stage": 3, "code": "III-1", "title": "Hall of Hanging Eyes",
		"enemies": ["eye_lantern", "bell_scrap"], "post_vn": "after_level_3_1",
		"camp_choices": [
			{"id": "s3_lantern", "title": "Claim: Lantern Sketch", "desc": "Add Lantern Sketch (+4 Clarity, +2 Might) & Heal 14 HP.", "card_id": "lantern_sketch", "heal": 14, "lore": "author_watcher"},
			{"id": "s3_stitch", "title": "Stitch the Spine", "desc": "Repair ALL Stage Ash cards, Heal 16 HP, +6 Clarity.", "stitch_stage": 9, "heal": 16, "clarity": 6, "lore": "elder_oath"},
			{"id": "s3_volley", "title": "Claim: Needle Volley", "desc": "Add Needle Volley (6 dmg + 3 Bleed ALL) & Heal 12 HP.", "card_id": "needle_volley", "heal": 12, "lore": "author_crimson"}
		]
	},
	{
		"index": 8, "stage": 3, "code": "III-2", "title": "The Last Margin",
		"enemies": ["wax_hound", "wax_warden"], "post_vn": "before_boss_3",
		"camp_choices": [
			{"id": "final_rest", "title": "Final Sanctuary", "desc": "Repair ALL Stage Ash cards, Heal 24 HP, +8 Clarity.", "stitch_stage": 9, "heal": 24, "clarity": 8, "lore": "final_truth"},
			{"id": "final_oath", "title": "Claim: Author's Oath", "desc": "Add Author's Oath [STAGE] + Heal 16 HP + +4 Clarity.", "card_id": "first_authors_oath", "heal": 16, "clarity": 4, "lore": "final_truth"},
			{"id": "final_sever", "title": "Claim: Sever the Page", "desc": "Add Sever the Page [STAGE] + Repair 2 Ash + Heal 14 HP.", "card_id": "sever_the_page", "stitch_stage": 2, "heal": 14, "lore": "final_truth"}
		]
	},
	{
		"index": 9, "stage": 3, "code": "III-BOSS", "title": "The Spine of All Pages",
		"enemies": ["hollow_watcher_boss"], "post_vn": "epilogue",
		"camp_choices": []
	}
]


static func get_starter_deck() -> Array[String]:
	return [
		"quill_lance",
		"paper_cut_flurry",
		"cross_out",
		"scrap_scratch",
		"wax_ward",
		"lead_margin",
		"iron_bookmark",
		"ink_bottle",
		"thread_and_needle",
		"lantern_sketch",
		"sever_the_page",
	]


static func get_card(card_id: String) -> Dictionary:
	if CARDS.has(card_id):
		return CARDS[card_id].duplicate(true)
	return CARDS["scrap_scratch"].duplicate(true)


static func get_enemy(enemy_id: String) -> Dictionary:
	if ENEMIES.has(enemy_id):
		return ENEMIES[enemy_id].duplicate(true)
	return ENEMIES["paper_moth"].duplicate(true)


static func get_level(idx: int) -> Dictionary:
	var clamped: int = clampi(idx, 0, LEVELS.size() - 1)
	return LEVELS[clamped].duplicate(true)
