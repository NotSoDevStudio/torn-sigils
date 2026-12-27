class_name ResultScreen
extends Control
## Victory / Defeat epilogue summary folio with run stats and replay button.

signal replay_pressed
signal title_pressed
signal codex_pressed


func setup(won: bool, state: CombatState) -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.texture = load("res://assets/art/bg_title.jpg")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)

	var wash := ColorRect.new()
	wash.set_anchors_preset(Control.PRESET_FULL_RECT)
	wash.color = Color(0.08, 0.06, 0.04, 0.55)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wash)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(640, 410)
	var accent: Color = ScrapbookStyle.GOLD if won else ScrapbookStyle.CRIMSON
	card.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.CREAM, accent, 4, 12, 28, 24, true))
	center.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(v)

	var title := ScrapbookStyle.make_label("ALL THREE STAGES CLEARED" if won else "FOLIO SHREDDED", 31, accent)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)

	var sub := ScrapbookStyle.make_label(
		"All three Elder Authors lie bound in calm ink. Your handwriting now echoes through the Fold."
		if won else
		"Your last scrap tore away into sepia dust—read the Guide, rotate Ward & Clarity, and try again!",
		16,
		ScrapbookStyle.INK_SOFT
	)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(sub)

	var stats_box := PanelContainer.new()
	stats_box.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.PARCHMENT, ScrapbookStyle.INK_SOFT, 1, 8, 18, 12, false))
	v.add_child(stats_box)
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 6)
	stats_box.add_child(sv)
	sv.add_child(ScrapbookStyle.make_label("Encounter Reached:  %s" % str(GameDatabase.get_level(state.current_level_index)["code"]), 15, ScrapbookStyle.INK))
	sv.add_child(ScrapbookStyle.make_label("Sigils Torn This Run:  %d" % state.cards_torn_this_run, 15, ScrapbookStyle.INK))
	sv.add_child(ScrapbookStyle.make_label("Total Damage Dealt:  %d" % state.total_damage_dealt, 15, ScrapbookStyle.INK))
	sv.add_child(ScrapbookStyle.make_label("Lore Entries Unlocked:  %d / %d" % [SaveManager.data.get("unlocked_lore", []).size(), StoryData.LORE_CODEX.size()], 15, ScrapbookStyle.TEAL))

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	v.add_child(row)

	var replay := Button.new()
	replay.text = "PLAY AGAIN"
	replay.custom_minimum_size = Vector2(170, 50)
	ScrapbookStyle.style_button(replay, ScrapbookStyle.CRIMSON, ScrapbookStyle.CRIMSON_BRIGHT, ScrapbookStyle.CREAM, ScrapbookStyle.INK, 8, 16, 10)
	replay.pressed.connect(func() -> void:
		AudioManager.play("paper_tear", -5.0)
		replay_pressed.emit()
	)
	row.add_child(replay)

	var codex := Button.new()
	codex.text = "LORE CODEX"
	codex.custom_minimum_size = Vector2(150, 50)
	ScrapbookStyle.style_button(codex, ScrapbookStyle.TEAL, ScrapbookStyle.TEAL_BRIGHT, ScrapbookStyle.CREAM, ScrapbookStyle.INK, 8, 16, 10)
	codex.pressed.connect(func() -> void:
		AudioManager.play("page_turn", -5.0)
		codex_pressed.emit()
	)
	row.add_child(codex)

	var home := Button.new()
	home.text = "TITLE"
	home.custom_minimum_size = Vector2(120, 50)
	ScrapbookStyle.style_button(home, ScrapbookStyle.PARCHMENT, ScrapbookStyle.CREAM, ScrapbookStyle.INK, ScrapbookStyle.INK, 8, 16, 10)
	home.pressed.connect(func() -> void:
		AudioManager.play("card_tap", -6.0)
		title_pressed.emit()
	)
	row.add_child(home)
