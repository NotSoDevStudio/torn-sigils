class_name StoryData
extends RefCounted
## Full 3-Stage first-person narrative ("I"), organic mechanic discovery (no Guide button), and 8-entry Lore Codex.

const LORE_CODEX: Array = [
	{
		"id": "origin_fold",
		"title": "I. The Fold",
		"era": "Entry 001",
		"body": "I didn't die—I slipped between drafts of the world. The Fold is a vast scrapbook stitched together by three nameless Authors. Out here, iron turns to chalk and fire dims to ink. Only what's written seems to hold weight."
	},
	{
		"id": "origin_ink",
		"title": "II. Why the Cards Exist",
		"era": "Entry 002",
		"body": "The creatures here don't fight with steel; they argue over what gets to stay on the page. Every card in my book is a torn strip from those older arguments. When I speak one aloud, the room briefly listens to me."
	},
	{
		"id": "origin_tear",
		"title": "III. The Law of Tearing",
		"era": "Entry 003",
		"body": "Every card I use rips apart the second it finishes. Ordinary slips stay in the Shredded pile until the fight ends. Gold-stamped Elder leaves burn straight to Ash and won't come back until I stitch them at a sanctuary."
	},
	{
		"id": "author_scribe",
		"title": "IV. The Pale Scribe",
		"era": "Elder Author I",
		"body": "First of the three. The Scribe built clean borders, quiet rooms, and sharp geometry. Its teal-ink slips steady my Clarity and patch torn seams—even if the Scribe itself couldn't stand what hid in the margins."
	},
	{
		"id": "author_crimson",
		"title": "V. The Crimson Binder",
		"era": "Elder Author II",
		"body": "Whenever a page pulled loose, the Binder sealed it down with hot wax and red thread. Its cards guard hard and leave cuts that keep bleeding turn after turn."
	},
	{
		"id": "author_watcher",
		"title": "VI. The Hollow Watcher",
		"era": "Elder Author III",
		"body": "Never wrote, never stitched—only stared until the ink came apart. Its gold-sealed Ritual cards can crack a monster wide open, at the cost of burning out for the whole Stage."
	},
	{
		"id": "elder_oath",
		"title": "VII. The First Signature",
		"era": "Secret Margin",
		"body": "I'm not the first person trapped in here. The Archivist used to walk these pages too, until it stayed long enough to forget the way home. Every win leaves a faint trace of my own handwriting in the spine."
	},
	{
		"id": "final_truth",
		"title": "VIII. The Blank Page",
		"era": "Final Truth",
		"body": "Maybe this place was never a prison at all. Just an unfinished book waiting for someone stubborn enough to decide whether to sign the final page—or tear it out and go home."
	}
]


const SCENES: Dictionary = {
	"intro": {
		"title": "Prologue — Cold Linen",
		"slides": [
			{
				"speaker": "ME",
				"voice_id": "mc_intro_1",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "I don't remember falling asleep. There's cold linen under my hands, damp glue and iron ink in the air, and a lamp beside me that won't light."
			},
			{
				"speaker": "ME",
				"voice_id": "mc_intro_2",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "Someone knotted a scrapbook to my wrist. Eleven torn cards are tucked inside. I only seem to have the breath—the ink—for three plays at a time. And the first slip I spoke split straight down the middle."
			},
			{
				"speaker": "JOURNAL NOTE",
				"portrait": "res://assets/art/enemy_paper_moth.png",
				"side": "right",
				"text": "Something folded from old newsprint just lifted off the page. I can already tell what it means to do before it moves—it hangs right over its wings. Most cards tear for the fight; gold ones burn to Ash for the whole Stage. Two loose scraps caught my eye:",
				"choices": [
					{
						"label": "Read the penciled margin  (+2 Max Clarity, unlock lore)",
						"branch": "margin_note",
						"bonus": {"max_clarity": 2, "lore": "origin_tear"}
					},
					{
						"label": "Break the cold wax seal  (Extra Ink Bottle, unlock lore)",
						"branch": "crimson_seal",
						"bonus": {"add_card": "ink_bottle", "lore": "author_crimson"}
					}
				]
			}
		]
	},
	"after_level_1": {
		"title": "Stage I-2 — Folded Wings",
		"slides": [
			{
				"speaker": "ME",
				"voice_id": "mc_s1_l1_win",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "It flattened right back into dry dust. That wax seal I put up actually took the hit—though it melted the second the turn rolled over. And when I steadied my lantern, my very next strike hit harder than the last."
			},
			{
				"speaker": "JOURNAL NOTE",
				"portrait": "res://assets/art/enemy_ink_scribe.png",
				"side": "right",
				"text": "Two more ahead in the gutter: a hunched Scribe dripping dark ink, and a cracked bell whose stare rattles my head. If my Clarity ever hits zero, I'll end up Frayed—and take a third more damage from everything here."
			}
		]
	},
	"after_level_2": {
		"title": "Stage I-3 — The Quiet Gutter",
		"slides": [
			{
				"speaker": "ME",
				"voice_id": "mc_s1_l2_win",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "My sleeve is still wet with red ink. That Bleed kept biting every turn until the fight ended. At least crossing a creature's name out leaves it Exposed—every blow after that bites half again as hard."
			},
			{
				"speaker": "JOURNAL NOTE",
				"portrait": "res://assets/art/enemy_wax_warden.png",
				"side": "right",
				"text": "Iron chains scrape across the spread ahead. A heavy Warden sealed in red wax is blocking the way to whoever runs this wing."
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
				"text": "\"Eleven scraps, carried by someone who doesn't even know why paper bleeds. Tell me—did you never wonder whose hands cut the first deck?\""
			},
			{
				"speaker": "ME",
				"voice_id": "mc_boss1_intro",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "I don't know anything about your old fights. I only know you're in my way—and I'll tear every last card in this book before I stay pinned to your desk."
			}
		]
	},
	"stage_1_clear": {
		"title": "Stage II — The Crimson Loom",
		"slides": [
			{
				"speaker": "ME",
				"voice_id": "mc_s1_clear",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "I thought beating it would open a door. Instead, turning its ledger just dropped me deeper—the paper down here smells like warm wax and red thread."
			},
			{
				"speaker": "JOURNAL NOTE",
				"portrait": "res://assets/art/enemy_needle_imp.png",
				"side": "right",
				"text": "Stage II belongs to the Crimson Binder. Its creations cut deep and leave Bleed stacked high. I should keep a salve ready, and save my thread for cards I can't afford to lose."
			}
		]
	},
	"after_level_2_1": {
		"title": "Stage II-2 — The Wax Kennels",
		"slides": [
			{
				"speaker": "ME",
				"voice_id": "mc_s2_l1_win",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "Scissors bolted to a wooden spool... I barely kept my coat together. And just past the crease, something folded out of old envelopes is pacing on stiff legs."
			},
			{
				"speaker": "JOURNAL NOTE",
				"portrait": "res://assets/art/enemy_wax_hound.png",
				"side": "right",
				"text": "Those hounds bite hard. If I keep leaning on the same tricks and tearing my best leaves early, I'll reach the Binder with nothing left but scraps."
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
				"text": "\"So much messy tearing. Hold still—let me pass the needle once, and nothing in your book will ever come loose again.\""
			},
			{
				"speaker": "ME",
				"voice_id": "mc_boss2_intro",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "Keep your needle. I've bled enough down here to know what your stitches cost."
			}
		]
	},
	"stage_2_clear": {
		"title": "Stage III — The Cold Spine",
		"slides": [
			{
				"speaker": "ME",
				"voice_id": "mc_s2_clear",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "Two wings behind me and still no way out. It's cold up near the spine. Even the blank margins feel less like paper now—more like eyelids waiting to open."
			},
			{
				"speaker": "JOURNAL NOTE",
				"portrait": "res://assets/art/enemy_eye_lantern.png",
				"side": "right",
				"text": "One Author left: the Hollow Watcher. Up here, the things hanging overhead go straight for my Clarity before they ever draw blood."
			}
		]
	},
	"after_level_3_1": {
		"title": "Stage III-2 — The Last Margin",
		"slides": [
			{
				"speaker": "ME",
				"voice_id": "mc_s3_l1_win",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "My temples ache where that lantern stared. Just one more stretch before the spine—heavy boots, wax seals, and a silence older than the rest of this place."
			},
			{
				"speaker": "JOURNAL NOTE",
				"portrait": "res://assets/art/enemy_wax_warden.png",
				"side": "right",
				"text": "An Envelope Hound and a Waxbound Warden, side by side. I need to save at least one gold leaf for whatever's waiting past them."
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
				"text": "\"Three wings of borrowed ink. Look at the shreds behind your heels. Did you really think you were escaping this book—or just finishing its last chapter?\""
			},
			{
				"speaker": "ME",
				"voice_id": "mc_boss3_intro",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "If every line down here ends in ash, then I'll write the last one myself."
			}
		]
	},
	"epilogue": {
		"title": "Ending — The Blank Page",
		"slides": [
			{
				"speaker": "JOURNAL NOTE",
				"portrait": "res://assets/art/boss_hollow_watcher_p2.png",
				"side": "right",
				"text": "The brass rings stopped turning. One by one, the eyes folded shut into quiet, unmarked paper. For the first time since I woke up, there isn't a whisper in the dust. Just a single blank leaf right under my pen."
			},
			{
				"speaker": "ME",
				"voice_id": "mc_epilogue",
				"portrait": "res://assets/art/player_cutout.png",
				"side": "left",
				"text": "Nobody else is holding the pen now. After all that tearing, I can't believe I'm hesitating over a little empty space. Do I sign my name here—or tear the page free and try to wake up?",
				"choices": [
					{
						"label": "Sign my name on the page  (Ending A: Stay as the Fourth Author)",
						"branch": "ending_author",
						"bonus": {"lore": "final_truth"}
					},
					{
						"label": "Tear the last page free  (Ending B: Wake up beside my lamp)",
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
