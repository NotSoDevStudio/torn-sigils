class_name GameDatabase
extends RefCounted
## Stage 1 cards (Attack, Defense, Support, Ritual), enemies, bosses, and level definitions.
## Every card carries deep origin lore and a Wear tier:
##   "LEVEL"    -> Tears into Shredded Pile for the rest of the level
##   "STAGE"    -> Tears into Ash Pile for the rest of the Stage (Elder Sigils!)
##   "REUSABLE" -> Crude scrap that never tears (prevents soft-locks, weak output)

const CARDS: Dictionary = {
	# ---------------- ATTACK ----------------
	"quill_lance": {
		"id": "quill_lance",
		"name": "Quill Lance",
		"category": "ATTACK",
		"cost": 1,
		"target": "ENEMY",
		"wear": "LEVEL",
		"damage": 9,
		"hits": 1,
		"short_desc": "Deal 9 dmg.",
		"lore_author": "The Pale Scribe",
		"lore": "Before iron was forged in the Fold, the Pale Scribe pierced silence with a goose-feather dipped in star-marrow. Every thrust writes a wound onto the target's margin—then splits the nib."
	},
	"paper_cut_flurry": {
		"id": "paper_cut_flurry",
		"name": "Paper Cut Flurry",
		"category": "ATTACK",
		"cost": 1,
		"target": "ENEMY",
		"wear": "LEVEL",
		"damage": 4,
		"hits": 3,
		"short_desc": "Deal 4 dmg × 3.",
		"lore_author": "The Fold's Winds",
		"lore": "The Fold hates stillness. Three jagged slips flickered from an unbound thesis and bled a hound of ash dry. One edge is dull; three edges remember."
	},
	"crimson_slash": {
		"id": "crimson_slash",
		"name": "Crimson Slash",
		"category": "ATTACK",
		"cost": 2,
		"target": "ENEMY",
		"wear": "LEVEL",
		"damage": 13,
		"hits": 1,
		"bleed": 3,
		"short_desc": "Deal 13 dmg.\nApply 3 Bleed.",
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
		"damage": 6,
		"hits": 1,
		"exposed": 2,
		"short_desc": "Deal 6 dmg.\nApply 2 Exposed.",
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
		"damage": 10,
		"hits": 1,
		"short_desc": "Deal 10 dmg to\nALL enemies.",
		"lore_author": "The Hollow Watcher",
		"lore": "When an elder being drags its nail across the seam between two pages, every cutout sharing the spread feels the tear."
	},
	"scrap_scratch": {
		"id": "scrap_scratch",
		"name": "Scrap Scratch",
		"category": "ATTACK",
		"cost": 1,
		"target": "ENEMY",
		"wear": "REUSABLE",
		"damage": 4,
		"hits": 1,
		"short_desc": "Deal 4 dmg.\nNever tears.",
		"lore_author": "Unknown Traveler",
		"lore": "Not a true sigil—just a dog-eared corner you keep folding back together. Eldritch beings laugh at it, yet it keeps your knuckles busy."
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
		"short_desc": "Gain 9 Ward.",
		"lore_author": "The Crimson Binder",
		"lore": "Dripped crimson seals harden faster than bronze when pressed against a whispered promise. Holds until the next stroke of the bell."
	},
	"folded_bastion": {
		"id": "folded_bastion",
		"name": "Folded Bastion",
		"category": "DEFENSE",
		"cost": 2,
		"target": "SELF",
		"wear": "LEVEL",
		"ward": 16,
		"clarity": 2,
		"short_desc": "Gain 16 Ward.\n+2 Clarity.",
		"lore_author": "The Pale Scribe",
		"lore": "Origami walls stacked nine creases thick. Within its paper geometry, monstrous eyes slide right past you looking for a flat surface."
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
		"exposed": 1,
		"short_desc": "Gain 7 Ward.\nApply 1 Exposed.",
		"lore_author": "The Crimson Binder",
		"lore": "Slipped firmly between an enemy's ribs to hold your place in the duel. It shields your turn while marking where the knife returns."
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
		"short_desc": "+2 Ink.\nDraw 1 card.",
		"lore_author": "The Pale Scribe",
		"lore": "A corked thumb-vial of spectral teal pigment drawn from beneath the Fold's floorboards. Smash the neck to act twice as fast."
	},
	"thread_and_needle": {
		"id": "thread_and_needle",
		"name": "Thread & Needle",
		"category": "SUPPORT",
		"cost": 1,
		"target": "SELF",
		"wear": "LEVEL",
		"ward": 4,
		"mend_level": 1,
		"short_desc": "Gain 4 Ward.\nMend 1 Torn card.",
		"lore_author": "The Crimson Binder",
		"lore": "Only the Binder dared stitch torn sigils back into service. The seam stays crooked, yet a mended card bites a second time."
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
		"short_desc": "+4 Clarity.\n+2 Might.",
		"lore_author": "The Hollow Watcher",
		"lore": "Draw a flame sharply enough and the Fold forgets it is dark. Steadied eyes strike truer through illusions of torn shadow."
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
		"lore": "Read aloud a single footnoted curse from the elder index. Even silent things begin to peel apart."
	},

	# ---------------- RITUAL / ELDER (STAGE-TORN!) ----------------
	"sever_the_page": {
		"id": "sever_the_page",
		"name": "Sever the Page",
		"category": "RITUAL",
		"cost": 2,
		"target": "ENEMY",
		"wear": "STAGE",
		"damage": 26,
		"hits": 1,
		"bleed": 4,
		"short_desc": "26 dmg + 4 Bleed.\n[STAGE TEAR]",
		"lore_author": "The Hollow Watcher",
		"lore": "An Elder Sigil torn from the spine of the First Book. Once ripped, its dust drifts out of Stage 1 until sewn back at a sanctuary."
	},
	"first_authors_oath": {
		"id": "first_authors_oath",
		"name": "Author's Oath",
		"category": "RITUAL",
		"cost": 1,
		"target": "SELF",
		"wear": "STAGE",
		"ward": 14,
		"heal": 8,
		"clarity": 4,
		"might": 3,
		"short_desc": "+14 Ward, +8 HP,\n+4 Clarity, +3 Might.\n[STAGE TEAR]",
		"lore_author": "The First Author",
		"lore": "A gold-leaf promise whispered before the sky became paper. Breaking its seal buys a miracle—once per stage."
	}
}


const ENEMIES: Dictionary = {
	"paper_moth": {
		"id": "paper_moth",
		"name": "Paper Moth",
		"subtitle": "Fold-Winged Lurker",
		"texture": "res://assets/art/enemy_paper_moth.png",
		"max_hp": 34,
		"is_boss": false,
		"intents": [
			{"type": "ATTACK", "label": "Wingbeat", "value": 6, "hits": 1},
			{"type": "DREAD_ATK", "label": "Staring Pollen", "value": 4, "dread": 2, "hits": 1},
			{"type": "WARD_ATK", "label": "Fold Shield", "ward": 6, "value": 5, "hits": 1},
		]
	},
	"ink_scribe": {
		"id": "ink_scribe",
		"name": "Ink Scribe",
		"subtitle": "Margin Stalker",
		"texture": "res://assets/art/enemy_ink_scribe.png",
		"max_hp": 30,
		"is_boss": false,
		"intents": [
			{"type": "ATTACK", "label": "Nib Jab", "value": 7, "hits": 1},
			{"type": "WARD_BUFF", "label": "Fresh Draft", "ward": 8, "might": 2},
			{"type": "DREAD_ATK", "label": "Blot Curse", "value": 5, "dread": 2, "hits": 1},
		]
	},
	"bell_scrap": {
		"id": "bell_scrap",
		"name": "Bell-Tongued Scrap",
		"subtitle": "Hollow Chime",
		"texture": "res://assets/art/enemy_bell_scrap.png",
		"max_hp": 26,
		"is_boss": false,
		"intents": [
			{"type": "DREAD_ATK", "label": "Toll of Eyes", "value": 4, "dread": 3, "hits": 1},
			{"type": "ATTACK", "label": "Clapper Strike", "value": 5, "hits": 2},
			{"type": "WARD_ATK", "label": "Brass Echo", "ward": 7, "value": 4, "hits": 1},
		]
	},
	"wax_warden": {
		"id": "wax_warden",
		"name": "Waxbound Warden",
		"subtitle": "Elite Seal-Bearer",
		"texture": "res://assets/art/enemy_wax_warden.png",
		"max_hp": 58,
		"is_boss": false,
		"intents": [
			{"type": "WARD_BUFF", "label": "Sealed Decree", "ward": 12, "might": 2},
			{"type": "ATTACK", "label": "Stamp Mace", "value": 11, "hits": 1},
			{"type": "DREAD_ATK", "label": "Wax Verdict", "value": 7, "dread": 3, "hits": 1},
			{"type": "ATTACK", "label": "Double Seal", "value": 5, "hits": 2},
		]
	},
	"archivist_boss": {
		"id": "archivist_boss",
		"name": "Archivist of Ash",
		"subtitle": "Keeper of Stage I",
		"texture": "res://assets/art/boss_archivist_p1.png",
		"phase2_texture": "res://assets/art/boss_archivist_p2.png",
		"phase2_name": "The Unbound Folio",
		"phase2_subtitle": "Phase II — Torn Awake",
		"phase2_line": "\"You dare tear MY pages?! Then READ what waits beneath the binding!\"",
		"max_hp": 92,
		"is_boss": true,
		"intents": [
			{"type": "ATTACK", "label": "Citation", "value": 9, "hits": 1},
			{"type": "DREAD_ATK", "label": "Redact Name", "value": 7, "dread": 3, "hits": 1},
			{"type": "WARD_BUFF", "label": "Ledger Wall", "ward": 14, "might": 2},
			{"type": "ATTACK", "label": "Two Footnotes", "value": 6, "hits": 2},
		],
		"phase2_intents": [
			{"type": "ATTACK", "label": "Ink Deluge", "value": 7, "hits": 2},
			{"type": "DREAD_ATK", "label": "Gaze of Margins", "value": 10, "dread": 4, "hits": 1},
			{"type": "ATTACK", "label": "Unbound Tear", "value": 15, "hits": 1},
			{"type": "WARD_BUFF", "label": "Astrolabe Seal", "ward": 12, "might": 3},
		]
	}
}


const LEVELS: Array = [
	{
		"index": 0,
		"code": "I-1",
		"title": "The Torn Threshold",
		"enemies": ["paper_moth"],
		"post_vn": "after_level_1",
		"camp_choices": [
			{"id": "add_crimson", "title": "Claim: Crimson Slash", "desc": "Add Crimson Slash (2 Ink, 13 dmg + 3 Bleed) to your Folio.", "card_id": "crimson_slash", "lore": "author_crimson"},
			{"id": "add_bastion", "title": "Claim: Folded Bastion", "desc": "Add Folded Bastion (2 Ink, 16 Ward + 2 Clarity) to your Folio.", "card_id": "folded_bastion", "lore": "author_scribe"},
			{"id": "rest_moth", "title": "Press Tea-Stained Cloth", "desc": "Restore 14 HP & 4 Clarity. Add Lantern Sketch to your Folio.", "heal": 14, "clarity": 4, "card_id": "lantern_sketch", "lore": "origin_tear"}
		]
	},
	{
		"index": 1,
		"code": "I-2",
		"title": "The Margin Choir",
		"enemies": ["ink_scribe", "bell_scrap"],
		"post_vn": "after_level_2",
		"camp_choices": [
			{"id": "add_rend", "title": "Claim: Margin Rend", "desc": "Add Margin Rend (2 Ink, 10 dmg to ALL enemies) to your Folio.", "card_id": "margin_rend", "lore": "author_watcher"},
			{"id": "add_whisper", "title": "Claim: Scribe's Whisper", "desc": "Add Scribe's Whisper (1 Ink, 3 Bleed + 2 Exposed + Draw 1).", "card_id": "scribes_whisper", "lore": "author_scribe"},
			{"id": "stitch_2", "title": "Sanctuary Stitch", "desc": "Repair up to 2 Stage-torn Elder cards & restore 10 HP.", "stitch_stage": 2, "heal": 10, "lore": "origin_tear"}
		]
	},
	{
		"index": 2,
		"code": "I-3",
		"title": "The Waxbound Vault",
		"enemies": ["wax_warden"],
		"post_vn": "before_boss",
		"camp_choices": [
			{"id": "stitch_all", "title": "Rebind the Spine", "desc": "Repair ALL Stage-torn Elder cards & restore 12 HP + 4 Clarity.", "stitch_stage": 9, "heal": 12, "clarity": 4, "lore": "elder_oath"},
			{"id": "add_oath", "title": "Claim: Author's Oath", "desc": "Add Elder Ritual (1 Ink, +14 Ward, +8 HP, +4 Clarity, +3 Might) [STAGE].", "card_id": "first_authors_oath", "lore": "elder_oath"},
			{"id": "add_sever", "title": "Claim: Sever the Page", "desc": "Add extra Sever the Page (2 Ink, 26 dmg + 4 Bleed) [STAGE].", "card_id": "sever_the_page", "lore": "author_watcher"}
		]
	},
	{
		"index": 3,
		"code": "I-BOSS",
		"title": "The Archivist's Desk",
		"enemies": ["archivist_boss"],
		"post_vn": "epilogue",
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
