class_name CampChoiceScreen
extends Control
## Between-level Sanctuary spread where players pick a new Sigil, Stitch Stage-torn Ash cards, or recover.

signal choice_picked(choice_data: Dictionary)

var _state: CombatState
var _choices: Array = []


func setup(combat_state: CombatState, choices: Array) -> void:
	_state = combat_state
	_choices = choices
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()


func _build_ui() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.texture = load("res://assets/art/bg_scrapbook.jpg")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)

	var wash := ColorRect.new()
	wash.set_anchors_preset(Control.PRESET_FULL_RECT)
	wash.color = Color(0.10, 0.07, 0.05, 0.36)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wash)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(1060, 0)
	v.add_theme_constant_override("separation", 20)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(v)

	var hdr := PanelContainer.new()
	hdr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	hdr.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.INK, ScrapbookStyle.GOLD, 2, 8, 26, 10, true))
	hdr.add_child(ScrapbookStyle.make_label("BETWEEN PAGES  —  CHOOSE ONE BOON", 22, ScrapbookStyle.CREAM))
	v.add_child(hdr)

	var stats_lbl := ScrapbookStyle.make_label(
		"HP: %d/%d   ·   CLARITY: %d/%d   ·   DECK: %d Sigils   ·   STAGE ASH (Torn): %d" % [
			_state.player_hp, _state.player_max_hp,
			_state.player_clarity, _state.player_max_clarity,
			_state.deck_master.size(),
			_state.ash_stage.size()
		],
		15,
		ScrapbookStyle.CREAM,
		true
	)
	stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(stats_lbl)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 22)
	v.add_child(row)

	var colors: Array[Color] = [ScrapbookStyle.CRIMSON, ScrapbookStyle.TEAL, ScrapbookStyle.GOLD]
	for i in range(_choices.size()):
		var ch: Dictionary = _choices[i]
		var col: Color = colors[i % colors.size()]
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(315, 250)
		card.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.CREAM, col, 3, 10, 18, 16, true))
		row.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 12)
		card.add_child(cv)

		var badge := PanelContainer.new()
		badge.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		badge.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(col, ScrapbookStyle.INK, 1, 4, 10, 3, false))
		badge.add_child(ScrapbookStyle.make_label("OPTION %d" % (i + 1), 11, ScrapbookStyle.CREAM))
		cv.add_child(badge)

		var t := ScrapbookStyle.make_label(str(ch["title"]), 20, ScrapbookStyle.INK)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cv.add_child(t)

		var d := ScrapbookStyle.make_label(str(ch["desc"]), 15, ScrapbookStyle.INK_SOFT)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cv.add_child(d)

		var pick := Button.new()
		pick.text = "BIND THIS CHOICE"
		pick.custom_minimum_size = Vector2(0, 46)
		pick.add_theme_font_size_override("font_size", 15)
		ScrapbookStyle.style_button(pick, col, col.lightened(0.18), ScrapbookStyle.CREAM, ScrapbookStyle.INK, 6, 14, 8)
		pick.pressed.connect(func() -> void:
			AudioManager.play("support", -5.0)
			Juice.vibrate(30)
			choice_picked.emit(ch)
		)
		cv.add_child(pick)
