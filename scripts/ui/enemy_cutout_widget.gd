class_name EnemyCutoutWidget
extends Control
## Animated paper-cutout enemy figurine with masking tape, idle wobble, intent badge, HP/Ward/status chips.

signal enemy_clicked(slot_idx: int)
signal intent_info_requested(tip: String)

var slot_idx: int = 0
var enemy_data: Dictionary = {}
var is_targeted: bool = false
var _time: float = 0.0
var _wobble_speed: float = 2.0
var _sprite: TextureRect
var _shadow: TextureRect
var _frame_panel: PanelContainer
var _intent_lbl: Label
var _intent_panel: PanelContainer
var _name_lbl: Label
var _hp_bar: ProgressBar
var _hp_lbl: Label
var _status_lbl: Label
var _ward_chip: PanelContainer
var _ward_lbl: Label
var _phase_tex: String = ""
var _base_sprite_pos: Vector2 = Vector2.ZERO


func setup(data: Dictionary, idx: int, is_boss_layout: bool = false) -> void:
	slot_idx = idx
	enemy_data = data
	_time = randf() * TAU
	_wobble_speed = randf_range(1.6, 2.5)
	custom_minimum_size = Vector2(360, 310) if is_boss_layout else Vector2(235, 295)
	size = custom_minimum_size
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_build_ui(is_boss_layout)
	refresh(data, false)


func _build_ui(is_boss_layout: bool) -> void:
	for ch in get_children():
		ch.queue_free()

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 4)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# Intent badge floating above cutout
	var intent_row := HBoxContainer.new()
	intent_row.alignment = BoxContainer.ALIGNMENT_CENTER
	intent_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(intent_row)

	_intent_panel = PanelContainer.new()
	_intent_panel.add_theme_stylebox_override("panel", ScrapbookStyle.make_seal_box(ScrapbookStyle.CRIMSON, 12, 12, 4))
	_intent_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intent_lbl = ScrapbookStyle.make_label("ATK 6", 13, ScrapbookStyle.CREAM)
	_intent_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_intent_panel.add_child(_intent_lbl)
	intent_row.add_child(_intent_panel)

	# Cutout stage area
	var stage := Control.new()
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.custom_minimum_size = Vector2(0, 210 if is_boss_layout else 190)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(stage)

	# Target selection backing ring
	_frame_panel = PanelContainer.new()
	_frame_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_frame_panel.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(Color(0.95, 0.90, 0.78, 0.0), Color(0.87, 0.71, 0.33, 0.0), 3, 14, 4, 4, false))
	_frame_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(_frame_panel)

	# Soft cutout drop shadow
	_shadow = TextureRect.new()
	_shadow.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shadow.offset_left = 10
	_shadow.offset_top = 12
	_shadow.offset_right = 2
	_shadow.offset_bottom = 4
	_shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shadow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_shadow.modulate = Color(0.08, 0.05, 0.03, 0.36)
	_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(_shadow)

	# Actual cutout illustration
	_sprite = TextureRect.new()
	_sprite.set_anchors_preset(Control.PRESET_FULL_RECT)
	_sprite.offset_left = 4
	_sprite.offset_top = 4
	_sprite.offset_right = -4
	_sprite.offset_bottom = -4
	_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(_sprite)
	_base_sprite_pos = _sprite.position

	# Little masking tape piece pinned at the top edge like a scrapbook photo!
	var tape := ScrapbookStyle.make_tape(Vector2(48, 13), -6.0 if slot_idx % 2 == 0 else 7.0)
	tape.position = Vector2(custom_minimum_size.x * 0.5 - 24, -2)
	stage.add_child(tape)

	# Name & HP strip
	var info_card := PanelContainer.new()
	info_card.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.CREAM, ScrapbookStyle.INK, 2, 6, 8, 5, true))
	info_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(info_card)

	var iv := VBoxContainer.new()
	iv.add_theme_constant_override("separation", 3)
	iv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_card.add_child(iv)

	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 6)
	name_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	iv.add_child(name_row)

	_name_lbl = ScrapbookStyle.make_label("Enemy", 13, ScrapbookStyle.INK)
	_name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_lbl.clip_text = true
	name_row.add_child(_name_lbl)

	_ward_chip = PanelContainer.new()
	_ward_chip.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.BRASS, ScrapbookStyle.INK, 1, 8, 6, 1, false))
	_ward_lbl = ScrapbookStyle.make_label("W 0", 11, ScrapbookStyle.CREAM)
	_ward_chip.add_child(_ward_lbl)
	name_row.add_child(_ward_chip)

	_hp_bar = ProgressBar.new()
	_hp_bar.custom_minimum_size = Vector2(0, 14)
	_hp_bar.show_percentage = false
	_hp_bar.add_theme_stylebox_override("background", ScrapbookStyle.make_paper_box(Color("3B2D22"), ScrapbookStyle.INK, 1, 4, 0, 0, false))
	_hp_bar.add_theme_stylebox_override("fill", ScrapbookStyle.make_paper_box(ScrapbookStyle.CRIMSON, ScrapbookStyle.INK, 0, 3, 0, 0, false))
	_hp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	iv.add_child(_hp_bar)

	var bot := HBoxContainer.new()
	bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	iv.add_child(bot)

	_hp_lbl = ScrapbookStyle.make_label("30/30", 11, ScrapbookStyle.INK_SOFT)
	_hp_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bot.add_child(_hp_lbl)

	_status_lbl = ScrapbookStyle.make_label("", 11, ScrapbookStyle.CRIMSON)
	bot.add_child(_status_lbl)


func refresh(data: Dictionary, targeted: bool) -> void:
	enemy_data = data
	is_targeted = targeted
	var alive: bool = bool(data.get("alive", true))
	visible = alive
	if not alive:
		return

	var tex_path: String = str(data.get("texture", ""))
	if tex_path != _phase_tex and ResourceLoader.exists(tex_path):
		_phase_tex = tex_path
		var tex: Texture2D = load(tex_path)
		_sprite.texture = tex
		_shadow.texture = tex

	_name_lbl.text = str(data.get("name", "Enemy"))
	var hp: int = int(data.get("hp", 1))
	var max_hp: int = maxi(1, int(data.get("max_hp", 1)))
	_hp_bar.max_value = max_hp
	_hp_bar.value = hp
	_hp_lbl.text = "HP %d/%d" % [hp, max_hp]

	var ward: int = int(data.get("ward", 0))
	_ward_chip.visible = ward > 0
	_ward_lbl.text = "WARD %d" % ward

	var tags: Array[String] = []
	var bl: int = int(data.get("bleed", 0))
	var ex: int = int(data.get("exposed", 0))
	var mi: int = int(data.get("might", 0))
	if bl > 0:
		tags.append("BLD %d" % bl)
	if ex > 0:
		tags.append("EXP %d" % ex)
	if mi > 0:
		tags.append("MGT +%d" % mi)
	_status_lbl.text = " · ".join(tags)

	# Intent badge
	var intent: Dictionary = data.get("intent", {})
	var itype: String = str(intent.get("type", "ATTACK"))
	var e_might: int = int(data.get("might", 0))
	var val: int = int(intent.get("value", 0)) + e_might
	var hits: int = int(intent.get("hits", 1))
	var txt: String = ""
	var badge_col: Color = ScrapbookStyle.CRIMSON

	match itype:
		"ATTACK":
			txt = ("ATK %d×%d" % [val, hits]) if hits > 1 else ("ATK %d" % val)
			badge_col = ScrapbookStyle.CRIMSON
		"BLEED_ATK":
			var bl_amt: int = int(intent.get("bleed", 2))
			txt = ("ATK %d×%d · BLD %d" % [val, hits, bl_amt]) if hits > 1 else ("ATK %d · BLD %d" % [val, bl_amt])
			badge_col = Color("7A1E24")
		"DREAD_ATK":
			txt = "ATK %d · DRD %d" % [val, int(intent.get("dread", 2))]
			badge_col = ScrapbookStyle.DREAD
		"WARD_ATK":
			txt = "WRD %d · ATK %d" % [int(intent.get("ward", 0)), val]
			badge_col = ScrapbookStyle.BRASS
		"WARD_BUFF":
			txt = "WRD %d · MGT +%d" % [int(intent.get("ward", 0)), int(intent.get("might", 0))]
			badge_col = ScrapbookStyle.TEAL
		_:
			txt = str(intent.get("label", "ACT"))

	_intent_lbl.text = txt
	_intent_panel.add_theme_stylebox_override("panel", ScrapbookStyle.make_seal_box(badge_col, 12, 12, 4))
	_intent_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	if not _intent_panel.gui_input.is_connected(_on_intent_gui_input):
		_intent_panel.gui_input.connect(_on_intent_gui_input)

	if targeted:
		_frame_panel.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(Color(0.95, 0.86, 0.56, 0.22), ScrapbookStyle.GOLD_BRIGHT, 3, 14, 4, 4, false))
	else:
		_frame_panel.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 14, 4, 4, false))


func _process(delta: float) -> void:
	if not visible or _sprite == null:
		return
	_time += delta * _wobble_speed
	_sprite.pivot_offset = _sprite.size * 0.5
	_shadow.pivot_offset = _shadow.size * 0.5
	var ang: float = sin(_time) * 1.4
	var bob: float = sin(_time * 1.5) * 3.0
	_sprite.rotation_degrees = ang
	_shadow.rotation_degrees = ang
	_sprite.offset_top = 4.0 + bob
	_sprite.offset_bottom = -4.0 + bob
	_shadow.offset_top = 12.0 + bob
	_shadow.offset_bottom = 4.0 + bob


func play_hit_recoil() -> void:
	if not is_instance_valid(_sprite):
		return
	var tw := create_tween()
	_sprite.modulate = Color(1.8, 0.55, 0.45, 1.0)
	tw.set_parallel(true)
	tw.tween_property(_sprite, "position:x", _base_sprite_pos.x + 18.0, 0.06)
	tw.tween_property(_sprite, "modulate", Color.WHITE, 0.22)
	tw.chain().tween_property(_sprite, "position:x", _base_sprite_pos.x, 0.14).set_trans(Tween.TRANS_ELASTIC)


func play_lunge() -> void:
	if not is_instance_valid(_sprite):
		return
	var tw := create_tween()
	tw.tween_property(_sprite, "position:x", _base_sprite_pos.x - 28.0, 0.10).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(_sprite, "position:x", _base_sprite_pos.x, 0.18).set_trans(Tween.TRANS_BACK)


func play_phase2_flash() -> void:
	if not is_instance_valid(_sprite):
		return
	var tw := create_tween()
	_sprite.modulate = Color(2.2, 1.8, 0.8, 1.0)
	_sprite.scale = Vector2(1.25, 1.25)
	tw.set_parallel(true)
	tw.tween_property(_sprite, "modulate", Color.WHITE, 0.55)
	tw.tween_property(_sprite, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC)


func _on_intent_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		var intent: Dictionary = enemy_data.get("intent", {})
		var nm: String = str(enemy_data.get("name", "Enemy"))
		var lbl: String = str(intent.get("label", "Action"))
		var itype: String = str(intent.get("type", "ATTACK"))
		var e_m: int = int(enemy_data.get("might", 0))
		var v: int = int(intent.get("value", 0)) + e_m
		var h: int = int(intent.get("hits", 1))
		var msg: String = "%s intends %s: " % [nm, lbl]
		if v > 0:
			msg += ("deals %d×%d dmg" % [v, h]) if h > 1 else ("deals %d dmg" % v)
		if intent.has("ward"):
			msg += (" · +%d Ward" % int(intent["ward"]))
		if intent.has("might"):
			msg += (" · +%d Might" % int(intent["might"]))
		if intent.has("bleed"):
			msg += (" · +%d Bleed/turn" % int(intent["bleed"]))
		if intent.has("dread"):
			msg += (" · -%d Clarity (Dread)" % int(intent["dread"]))
		intent_info_requested.emit(msg)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		enemy_clicked.emit(slot_idx)
