class_name VoiceLines
extends RefCounted
## Manifest of Main Character ("Bound Traveler") voice lines ready for Gemini TTS (`gemini-3.8-flash-tts`).
## When generated, WAV files drop into `res://assets/voice/<id>.wav` and AudioManager plays them automatically.

const LINES: Array = [
	{"id": "mc_intro_1", "style": "bewildered, hushed", "text": "Okay... this isn't my desk. Why does the sky smell like warm glue and old rain? And why are those stars pinned in with brass tacks?"},
	{"id": "mc_intro_2", "style": "curious, uneasy", "text": "A twine-bound scrapbook? Wait... eleven torn cards are tucked inside. Every time I touch one, something whispers how to hurt the monsters here."},
	{"id": "mc_s1_l1_win", "style": "relieved, breathless", "text": "Phew... it flattened right back into dry confetti. Better watch my Ward and Clarity next time... the Ink Scribe ahead looks way meaner."},
	{"id": "mc_s1_l2_win", "style": "determined, steady", "text": "My hands are shaking, but I'm learning their rhythm. Every enemy telegraphs its next move right above its head... I just need to read before I tear."},
	{"id": "mc_boss1_intro", "style": "defiant, tense", "text": "I didn't ask to fall into your book. If the only language you respect is Sigils... then let's see how yours hold up."},
	{"id": "mc_s1_clear", "style": "shocked, anxious", "text": "Wait... that wasn't the exit! Turning the Archivist's page just dropped me deeper into red thread and hot sealing wax..."},
	{"id": "mc_s2_l1_win", "style": "nervous, wry", "text": "Those scissors were way too close to my scarf. Hold on... are those... dogs folded out of envelopes?"},
	{"id": "mc_boss2_intro", "style": "brave, sharp", "text": "Try it. I've got a notebook full of teeth and a very sharp pen."},
	{"id": "mc_s2_clear", "style": "quiet, resolute", "text": "Two Elder Authors down... one left. It's cold up here near the spine. Even the margins feel like they're blinking at me."},
	{"id": "mc_s3_l1_win", "style": "focused, tired", "text": "Almost there. Just one more guard post between me and the thing that wrote this whole nightmare."},
	{"id": "mc_boss3_intro", "style": "fierce, determined", "text": "Then it's time to tear the final page. Let's finish this!"},
	{"id": "mc_epilogue", "style": "reflective, soft", "text": "The book is open... and nobody else is holding the pen anymore. What should I do with the last page?"},
]
