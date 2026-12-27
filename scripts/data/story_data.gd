class_name StoryData
extends RefCounted
## Visual Novel scenes, branching choices, and deep Sigil Lore Codex entries.

const LORE_CODEX: Array = [
	{
		"id": "origin_fold",
		"title": "I. The Fold",
		"era": "Entry 001",
		"body": "You did not die—you slipped between two drafts of reality. The Fold is a scrapbook of forgotten worlds, stitched together by three nameless Elder Authors. Here, steel rusts into graphite and fire fades to chalk. Only ink binds."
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
		"body": "A sentence spoken too carelessly loses its teeth. Every cast rips the fibers of the card—scattering it to the Shredded Pile until the skirmish closes. Stronger Elder Sigils burn down to Ash and refuse to return until stitched at a sanctuary."
	},
	{
		"id": "author_scribe",
		"title": "IV. The Pale Scribe",
		"era": "Elder Author I",
		"body": "First of the Three. The Pale Scribe wrote clean borders, geometry, and silence. Its teal-ink Sigils sharpen Clarity and mend crooked seams—yet even the Scribe feared what crept inside the white margins."
	},
	{
		"id": "author_crimson",
		"title": "V. The Crimson Binder",
		"era": "Elder Author II",
		"body": "Whenever a page threatened to escape the book, the Binder poured hot wax over the seam and pressed a brass crest until it cooled. Its crimson cards bleed steadily and defend without flinching."
	},
	{
		"id": "author_watcher",
		"title": "VI. The Hollow Watcher",
		"era": "Elder Author III",
		"body": "Neither wrote nor bound—only stared until the ink shivered apart. The gold-sealed Ritual cards carry the Watcher's gaze: devastating enough to break a god's mask, violent enough to tear across the entire Stage."
	},
	{
		"id": "elder_oath",
		"title": "VII. The First Signature",
		"era": "Secret Margin",
		"body": "Rumors whisper that the Archivist of Ash was once a traveler like you who stayed long enough to finish Stage III. Every victory leaves a tiny thread of your handwriting in the spine."
	}
]


const SCENES: Dictionary = {
	"intro": {
		"title": "Prologue — Waking in the Fold",
		"slides": [
			{
				"speaker": "NARRATOR",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "The sky above you smells of warm glue and old rain. Pages the size of cathedrals drift lazily across sepia darkness, pinned by brass stars."
			},
			{
				"speaker": "THE FOLIO",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "A stitched book tightens around your wrist. Inside sit eleven torn scraps of testimony—Sigils. In this realm, weapons are meaningless. Only what is written—and ripped—holds power."
			},
			{
				"speaker": "THE FOLIO",
				"portrait": "res://assets/art/enemy_paper_moth.png",
				"side": "right",
				"text": "Something with newsprint wings unpins itself from the margin ahead. Before it strikes, you spot two loose anomalies tucked inside your cover...",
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
		"title": "Chapter I-2 — Dust of Wings",
		"slides": [
			{
				"speaker": "NARRATOR",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "The Paper Moth flattens back into dry confetti. Every Sigil you tore flutters back together slowly—except the heavy gold dust of any Elder card, which still lingers in Ash."
			},
			{
				"speaker": "THE FOLIO",
				"portrait": "res://assets/art/enemy_ink_scribe.png",
				"side": "right",
				"text": "\"Every time you tear a card, the Fold remembers your grip,\" a quill scratches nearby. Ahead, the Margin Choir tunes a cracked brass bell..."
			}
		]
	},
	"after_level_2": {
		"title": "Chapter I-3 — The Quiet Gutter",
		"slides": [
			{
				"speaker": "NARRATOR",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "Ink puddles settle into calm mirror pools. Between the dead scraps lies a fragment signed by the Crimson Binder—warning that Stage I's vault is guarded by living wax."
			},
			{
				"speaker": "THE FOLIO",
				"portrait": "res://assets/art/enemy_wax_warden.png",
				"side": "right",
				"text": "Heavy brass chains drag across parchment. The Waxbound Warden refuses to let unindexed travelers reach the Archivist's desk."
			}
		]
	},
	"before_boss": {
		"title": "Final Page — The Archivist's Desk",
		"slides": [
			{
				"speaker": "ARCHIVIST OF ASH",
				"portrait": "res://assets/art/boss_archivist_p1.png",
				"side": "right",
				"text": "\"Eleven scraps, stitched by shaking hands. Curious. Did you never wonder who cut the first deck so cleanly—or why every fight ends with paper in pieces?\""
			},
			{
				"speaker": "ARCHIVIST OF ASH",
				"portrait": "res://assets/art/boss_archivist_p1.png",
				"side": "right",
				"text": "\"I am the Curator of Stage I. Show me which Sigils you chose to spare... and which ones you were foolish enough to tear.\""
			}
		]
	},
	"epilogue": {
		"title": "Stage I Complete — Signed in Ash",
		"slides": [
			{
				"speaker": "NARRATOR",
				"portrait": "res://assets/art/boss_archivist_p2.png",
				"side": "right",
				"text": "The fractured astrolabe stops spinning. Dozens of golden eyes blink shut like lanterns blown out at dawn, collapsing into neat, numbered leaves."
			},
			{
				"speaker": "THE FOLIO",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "A fresh bookmark slides beneath your thumb—warm, crimson, and faintly glowing with spectral teal. Beneath Stage I's title, a line now reads in your handwriting..."
			},
			{
				"speaker": "NARRATOR",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "\"To survive the Fold, spend the right story at the right moment.\" Stage I is cleared—check the Lore Codex to read every discovered origin."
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
