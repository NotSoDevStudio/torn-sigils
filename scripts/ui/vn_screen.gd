class_name VNScreen
extends Control
## Visual Novel dialogue spread on the open eldritch scrapbook with cutout portraits and branching choices.

signal scene_finished(chosen_bonus: Dictionary)

var _scene_data: Dictionary = {}
var _slide_idx: int = 0
var _full_text: String = ""
var _shown_chars: float = 0.0
var _typing: bool = false
var _chosen_bonus: Dictionary = {}

var _chapter_lbl: Label
var _portrait_left: TextureRect
var _portrait_right: TextureRect
var _speaker_lbl: Label
var _body_lbl: Label
var _choices_box: VBoxContainer
var _next_hint: Label
var _time: float = 0.0


func setup(scene_id: String) -> void:
	_scene_data = StoryData.get_scene(scene_id)
	_slide_idx = 0
	_chosen_bonus = {}
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_show_slide()


func _build_ui() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.texture = load("res://assets/art/bg_scrapbook.jpg")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)

	# Subtle dark wash so dialogue pops cleanly
	var wash := ColorRect.new()
	wash.set_anchors_preset(Control.PRESET_FULL_RECT)
	wash.color = Color(0.11, 0.08, 0.06, 0.28)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wash)

	# Top chapter ribbon
	var top_panel := PanelContainer.new()
	top_panel.anchor_left = 0.04
	top_panel.anchor_top = 0.04
	top_panel.anchor_right = 0.56
	top_panel.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.INK, ScrapbookStyle.GOLD, 2, 6, 16, 8, true))
	add_child(top_panel)
	_chapter_lbl = ScrapbookStyle.make_label(str(_scene_data.get("title", "")), 16, ScrapbookStyle.CREAM)
	top_panel.add_child(_chapter_lbl)

	# Skip button top-right
	var skip_btn := Button.new()
	skip_btn.text = "SKIP STORY"
	skip_btn.anchor_left = 0.84
	skip_btn.anchor_top = 0.04
	skip_btn.anchor_right = 0.96
	skip_btn.custom_minimum_size = Vector2(130, 38)
	ScrapbookStyle.style_button(skip_btn, ScrapbookStyle.PARCHMENT, ScrapbookStyle.CREAM, ScrapbookStyle.INK, ScrapbookStyle.INK, 6, 10, 6)
	skip_btn.pressed.connect(func() -> void:
		var slides: Array = _scene_data.get("slides", [])
		for s in slides:
			if s.has("choices"):
				_slide_idx = slides.find(s)
				_show_slide()
				return
		AudioManager.stop_voice()
		AudioManager.play("page_turn", -6.0)
		scene_finished.emit(_chosen_bonus)
	)
	add_child(skip_btn)

	# Left & right cutout portrait slots
	_portrait_left = TextureRect.new()
	_portrait_left.anchor_left = 0.07
	_portrait_left.anchor_top = 0.14
	_portrait_left.anchor_right = 0.36
	_portrait_left.anchor_bottom = 0.68
	_portrait_left.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_left.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_portrait_left)

	_portrait_right = TextureRect.new()
	_portrait_right.anchor_left = 0.62
	_portrait_right.anchor_top = 0.13
	_portrait_right.anchor_right = 0.93
	_portrait_right.anchor_bottom = 0.68
	_portrait_right.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_right.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_portrait_right)

	# Dialogue paper strip at bottom
	var dlg := PanelContainer.new()
	dlg.anchor_left = 0.05
	dlg.anchor_top = 0.63
	dlg.anchor_right = 0.95
	dlg.anchor_bottom = 0.95
	dlg.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.CREAM, ScrapbookStyle.INK, 3, 8, 22, 16, true))
	dlg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dlg)

	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 8)
	dv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg.add_child(dv)

	var sp_row := HBoxContainer.new()
	sp_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dv.add_child(sp_row)

	var sp_badge := PanelContainer.new()
	sp_badge.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.CRIMSON, ScrapbookStyle.INK, 2, 4, 12, 3, false))
	_speaker_lbl = ScrapbookStyle.make_label("NARRATOR", 13, ScrapbookStyle.CREAM)
	sp_badge.add_child(_speaker_lbl)
	sp_row.add_child(sp_badge)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp_row.add_child(spacer)

	_next_hint = ScrapbookStyle.make_label("TAP TO CONTINUE  ▸", 12, ScrapbookStyle.INK_SOFT)
	sp_row.add_child(_next_hint)

	_body_lbl = ScrapbookStyle.make_label("", 19, ScrapbookStyle.INK)
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dv.add_child(_body_lbl)

	_choices_box = VBoxContainer.new()
	_choices_box.add_theme_constant_override("separation", 8)
	dv.add_child(_choices_box)


func _show_slide() -> void:
	var slides: Array = _scene_data.get("slides", [])
	if _slide_idx >= slides.size():
		scene_finished.emit(_chosen_bonus)
		return
	var slide: Dictionary = slides[_slide_idx]
	_speaker_lbl.text = str(slide.get("speaker", "NARRATOR"))
	_full_text = str(slide.get("text", ""))
	_body_lbl.text = ""
	_shown_chars = 0.0
	_typing = true
	AudioManager.stop_voice()
	var vid: String = str(slide.get("voice_id", ""))
	if vid != "":
		AudioManager.play_voice(vid)

	var ppath: String = str(slide.get("portrait", ""))
	var side: String = str(slide.get("side", "left"))
	var tex: Texture2D = load(ppath) if ResourceLoader.exists(ppath) else null
	if side == "left":
		_portrait_left.texture = tex
		_portrait_left.modulate = Color.WHITE
		_portrait_right.modulate = Color(0.55, 0.50, 0.45, 0.45)
	else:
		_portrait_right.texture = tex
		_portrait_right.modulate = Color.WHITE
		_portrait_left.modulate = Color(0.55, 0.50, 0.45, 0.45)

	for ch in _choices_box.get_children():
		ch.queue_free()

	var choices: Array = slide.get("choices", [])
	_next_hint.visible = choices.is_empty()
	if not choices.is_empty():
		for ch_data in choices:
			var btn := Button.new()
			btn.text = str(ch_data["label"])
			btn.custom_minimum_size = Vector2(0, 42)
			btn.add_theme_font_size_override("font_size", 15)
			ScrapbookStyle.style_button(btn, ScrapbookStyle.PARCHMENT, ScrapbookStyle.CREAM, ScrapbookStyle.INK, ScrapbookStyle.CRIMSON, 6, 16, 8)
			btn.pressed.connect(func() -> void:
				AudioManager.play("paper_tear", -5.0)
				Juice.vibrate(30)
				var bonus: Dictionary = ch_data.get("bonus", {})
				_chosen_bonus = bonus
				SaveManager.data["last_branch"] = str(ch_data.get("branch", ""))
				SaveManager.save_data()
				_slide_idx += 1
				_show_slide()
			)
			_choices_box.add_child(btn)


func _process(delta: float) -> void:
	_time += delta * 1.6
	if is_instance_valid(_portrait_left):
		_portrait_left.pivot_offset = _portrait_left.size * 0.5
		_portrait_left.rotation_degrees = sin(_time) * 1.3
	if is_instance_valid(_portrait_right):
		_portrait_right.pivot_offset = _portrait_right.size * 0.5
		_portrait_right.rotation_degrees = -sin(_time * 1.1) * 1.4

	if _typing:
		_shown_chars += delta * 58.0
		var count: int = mini(_full_text.length(), int(_shown_chars))
		_body_lbl.text = _full_text.substr(0, count)
		if count >= _full_text.length():
			_typing = false


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var slides: Array = _scene_data.get("slides", [])
		if _slide_idx >= slides.size():
			return
		var slide: Dictionary = slides[_slide_idx]
		if _typing:
			_typing = false
			_body_lbl.text = _full_text
			accept_event()
		elif slide.get("choices", []).is_empty():
			AudioManager.play("page_turn", -6.0)
			Juice.vibrate(14)
			_slide_idx += 1
			_show_slide()
			accept_event()
