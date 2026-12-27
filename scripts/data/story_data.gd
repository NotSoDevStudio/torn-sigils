class_name StoryData
extends RefCounted
## Complete 3-Stage storyline, branching prologue/finale choices, and 8-entry deep Lore Codex.

const LORE_CODEX: Array = [
	{
		"id": "origin_fold",
		"title": "I. The Fold",
		"era": "Entry 001",
		"body": "You did not die—you slipped between two drafts of reality. The Fold is a scrapbook of forgotten worlds, stitched by three Elder Authors. Here, steel rusts into graphite and fire fades to chalk. Only ink binds."
	},
	{
		"id": "origin_ink",
		"title": "II. Why the Cards Exist",
		"era": "Entry 002",
		"body": "Eldritch beings do not duel with claws; they argue over what is permitted to exist. Each Sigil Card is a torn strip of testimony from those ancient arguments. When a human speaks a Sigil, the Fold briefly treats you as an author."
	},
	{
		"id": "origin_tear",
		"title": "III. The Law of Tearing",
		"era": "Entry 003",
		"body": "A sentence spoken carelessly loses its teeth. Every cast rips the card into the Shredded Pile until the skirmish closes. Gold-sealed Elder Sigils burn to Stage Ash and refuse to return until stitched at a sanctuary."
	},
	{
		"id": "author_scribe",
		"title": "IV. The Pale Scribe",
		"era": "Elder Author I",
		"body": "Ruler of Stage I. The Pale Scribe wrote clean borders, geometry, and silence. Its teal-ink Sigils sharpen Clarity and mend crooked seams—yet even the Scribe feared what crept inside the white margins."
	},
	{
		"id": "author_crimson",
		"title": "V. The Crimson Binder",
		"era": "Elder Author II",
		"body": "Ruler of Stage II. Whenever a page threatened to escape the book, the Binder poured hot wax over the seam and sewed it shut. Its cards defend harshly and bleed without mercy."
	},
	{
		"id": "author_watcher",
		"title": "VI. The Hollow Watcher",
		"era": "Elder Author III",
		"body": "Ruler of Stage III. Neither wrote nor bound—only stared until the ink shivered apart. Its gold-sealed Ritual cards crack gods open, yet burn your Folio down to Ash."
	},
	{
		"id": "elder_oath",
		"title": "VII. The First Signature",
		"era": "Secret Margin",
		"body": "The Archivist of Ash was once a traveler like you who stayed long enough to finish Stage III. Every victory leaves a tiny thread of your handwriting inside the spine."
	},
	{
		"id": "final_truth",
		"title": "VIII. The Blank Page",
		"era": "Final Truth",
		"body": "The Fold was never a prison. It was an unfinished novel waiting for one stubborn human with spectacles, a dip pen, and enough courage to decide whether to close the book—or keep writing."
	}
]


const SCENES: Dictionary = {
	"intro": {
		"title": "Prologue — Waking in the Fold",
		"slides": [
			{
				"speaker": "TRAVELER",
				"voice_id": "mc_intro_1",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "\"Okay... this isn't my desk. Why does the sky smell like warm glue and old rain? And why are those stars pinned in with brass tacks?\""
			},
			{
				"speaker": "TRAVELER",
				"voice_id": "mc_intro_2",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "\"A twine-bound scrapbook? Wait—eleven torn cards are tucked inside. Every time I touch one, something whispers how to hurt the monsters here.\""
			},
			{
				"speaker": "THE FOLIO",
				"portrait": "res://assets/art/enemy_paper_moth.png",
				"side": "right",
				"text": "A Paper Moth unpins itself from the margin. Before it strikes, two loose anomalies flutter from your cover...",
				"choices": [
					{
						"label": "Read the Torn Margin Note  (+2 Max Clarity, unlock lore)",
						"branch": "margin_note",
						"bonus": {"max_clarity": 2, "lore": "origin_tear"}
					},
					{
						"label": "Break the Crimson Seal  (Extra Ink Bottle, unlock lore)",
						"branch": "crimson_seal",
						"bonus": {"add_card": "ink_bottle", "lore": "author_crimson"}
					}
				]
			}
		]
	},
	"after_level_1": {
		"title": "Stage I-2 — Dust of Wings",
		"slides": [
			{
				"speaker": "TRAVELER",
				"voice_id": "mc_s1_l1_win",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "\"Phew... it flattened right back into dry confetti. Better watch my Ward and Clarity next time—the Ink Scribe ahead looks way meaner.\""
			},
			{
				"speaker": "THE FOLIO",
				"portrait": "res://assets/art/enemy_ink_scribe.png",
				"side": "right",
				"text": "Two shadows step from the gutter: an Ink Scribe dripping Bleed, and a Bell-Tongued Scrap waiting to rattle your Clarity."
			}
		]
	},
	"after_level_2": {
		"title": "Stage I-3 — The Quiet Gutter",
		"slides": [
			{
				"speaker": "TRAVELER",
				"voice_id": "mc_s1_l2_win",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "\"My hands are shaking, but I'm learning their rhythm. Every enemy telegraphs its next move right above its head—I just need to read before I tear.\""
			},
			{
				"speaker": "THE FOLIO",
				"portrait": "res://assets/art/enemy_wax_warden.png",
				"side": "right",
				"text": "Chains drag across ruled paper. The Waxbound Warden guards the desk of Stage I's ruler."
			}
		]
	},
	"before_boss_1": {
		"title": "Stage I Boss — The Archivist's Desk",
		"slides": [
			{
				"speaker": "ARCHIVIST OF ASH",
				"portrait": "res://assets/art/boss_archivist_p1.png",
				"side": "right",
				"text": "\"Eleven scraps, stitched by shaking hands. Did you never wonder who cut the first deck so cleanly—or why every fight ends in torn paper?\""
			},
			{
				"speaker": "TRAVELER",
				"voice_id": "mc_boss1_intro",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "\"I didn't ask to fall into your book. If the only language you respect is Sigils—then let's see how yours hold up.\""
			}
		]
	},
	"stage_1_clear": {
		"title": "Stage II — The Crimson Binder's Loom",
		"slides": [
			{
				"speaker": "TRAVELER",
				"voice_id": "mc_s1_clear",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "\"Wait—that wasn't the exit! Turning the Archivist's page just dropped me deeper into red thread and hot sealing wax...\""
			},
			{
				"speaker": "THE FOLIO",
				"portrait": "res://assets/art/enemy_needle_imp.png",
				"side": "right",
				"text": "Stage II begins. Here rules the Crimson Binder, whose tailors and hounds shred carelessly exposed flesh with Bleed."
			}
		]
	},
	"after_level_2_1": {
		"title": "Stage II-2 — The Wax Kennels",
		"slides": [
			{
				"speaker": "TRAVELER",
				"voice_id": "mc_s2_l1_win",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "\"Those scissors were way too close to my scarf. Hold on—are those... dogs folded out of envelopes?\""
			},
			{
				"speaker": "THE FOLIO",
				"portrait": "res://assets/art/enemy_wax_hound.png",
				"side": "right",
				"text": "An Envelope Hound snaps its brass jaw. Keep Ward high and cure Bleed before it stacks!"
			}
		]
	},
	"before_boss_2": {
		"title": "Stage II Boss — The Crimson Loom",
		"slides": [
			{
				"speaker": "THE CRIMSON BINDER",
				"portrait": "res://assets/art/boss_crimson_binder.png",
				"side": "right",
				"text": "\"So much messy tearing! Come closer, little traveler—I will sew every loose page shut with red yarn.\""
			},
			{
				"speaker": "TRAVELER",
				"voice_id": "mc_boss2_intro",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "\"Try it. I've got a notebook full of teeth and a very sharp pen.\""
			}
		]
	},
	"stage_2_clear": {
		"title": "Stage III — The Hollow Watcher's Spine",
		"slides": [
			{
				"speaker": "TRAVELER",
				"voice_id": "mc_s2_clear",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "\"Two Elder Authors down... one left. It's cold up here near the spine. Even the margins feel like they're blinking at me.\""
			},
			{
				"speaker": "THE FOLIO",
				"portrait": "res://assets/art/enemy_eye_lantern.png",
				"side": "right",
				"text": "Final Stage: The Hollow Watcher's Spine. Protect your Clarity—falling Frayed here is lethal."
			}
		]
	},
	"after_level_3_1": {
		"title": "Stage III-2 — The Last Margin",
		"slides": [
			{
				"speaker": "TRAVELER",
				"voice_id": "mc_s3_l1_win",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "\"Almost there. Just one more guard post between me and the thing that wrote this whole nightmare.\""
			},
			{
				"speaker": "THE FOLIO",
				"portrait": "res://assets/art/enemy_wax_warden.png",
				"side": "right",
				"text": "An Envelope Hound and a Waxbound Warden stand shoulder to shoulder. Spend your Sigils wisely."
			}
		]
	},
	"before_boss_3": {
		"title": "Final Boss — The Spine of All Pages",
		"slides": [
			{
				"speaker": "THE HOLLOW WATCHER",
				"portrait": "res://assets/art/boss_hollow_watcher.png",
				"side": "right",
				"text": "\"Three chapters you have wandered. Count the shreds behind you. Tell me—did you ever realize you were writing your own ending?\""
			},
			{
				"speaker": "TRAVELER",
				"voice_id": "mc_boss3_intro",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "\"Then it's time to tear the final page. Let's finish this!\""
			}
		]
	},
	"epilogue": {
		"title": "Ending — The Blank Page",
		"slides": [
			{
				"speaker": "NARRATOR",
				"portrait": "res://assets/art/boss_hollow_watcher_p2.png",
				"side": "right",
				"text": "The concentric rings crack and drift like dry leaves. Silence fills the Fold for the first time since you arrived. One blank cream page remains beneath your pen."
			},
			{
				"speaker": "TRAVELER",
				"voice_id": "mc_epilogue",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "\"The book is open... and nobody else is holding the pen anymore. What should I do with the last page?\"",
				"choices": [
					{
						"label": "Sign Your Name  (Ending A: New Author of the Fold)",
						"branch": "ending_author",
						"bonus": {"lore": "final_truth"}
					},
					{
						"label": "Tear Out the Last Page  (Ending B: Wake Up Home)",
						"branch": "ending_wake",
						"bonus": {"lore": "final_truth"}
					}
				]
			}
		]
	}
}


static func get_scene(scene_id: String) -> Dictionary:
	return SCENES.get(scene_id, SCENES["intro"]).duplicate(true)


static func get_codex_entry(lore_id: String) -> Dictionary:
	for entry in LORE_CODEX:
		if entry["id"] == lore_id:
			return entry
	return {}
