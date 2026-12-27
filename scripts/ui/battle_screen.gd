class_name BattleScreen
extends Control
## Main tactical card battle arena with paper-cutout characters, Ink/Clarity/Ward, Wear & Tear piles, and full juice.

signal battle_won
signal battle_lost
signal codex_requested
signal menu_requested
signal modal_opened(modal: Control)

var _state: CombatState
var _selected_hand_idx: int = -1
var _selected_enemy_idx: int = 0
var _busy: bool = false
var _shake_trauma: float = 0.0
var _time: float = 0.0
var _arena_base_pos: Vector2 = Vector2.ZERO

var _arena_root: Control
var _level_lbl: Label
var _turn_lbl: Label
var _feed_lbl: Label
var _player_cutout: TextureRect
var _player_shadow: TextureRect
var _enemies_box: HBoxContainer
var _enemy_widgets: Array[EnemyCutoutWidget] = []

var _hp_bar: ProgressBar
var _hp_lbl: Label
var _clarity_bar: ProgressBar
var _clarity_lbl: Label
var _ward_lbl: Label
var _might_lbl: Label
var _bleed_pill: PanelContainer
var _bleed_lbl: Label
var _ink_lbl: Label

var _hand_box: HBoxContainer
var _hint_lbl: Label
var _play_btn: Button
var _end_turn_btn: Button
var _draw_btn: Button
var _shred_btn: Button
var _ash_btn: Button
var _banner_panel: PanelContainer
var _banner_lbl: Label


func setup(combat_state: CombatState) -> void:
	_state = combat_state
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_rebuild_enemies()
	_refresh_all()
	var lvl: Dictionary = GameDatabase.get_level(_state.current_level_index)
	_show_banner("%s  ·  %s" % [str(lvl["code"]), str(lvl["title"])], ScrapbookStyle.INK, 1.5)


func _build_ui() -> void:
	# Fixed full-bleed scrapbook table background
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.texture = load("res://assets/art/bg_scrapbook.jpg")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)

	# Shakeable arena layer
	_arena_root = Control.new()
	_arena_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_arena_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_arena_root)
	_arena_base_pos = _arena_root.position

	# === TOP DOSSIER BAR ===
	var top_bar := HBoxContainer.new()
	top_bar.anchor_left = 0.025
	top_bar.anchor_top = 0.022
	top_bar.anchor_right = 0.975
	top_bar.offset_bottom = 44
	top_bar.add_theme_constant_override("separation", 10)
	add_child(top_bar)

	var lvl_badge := PanelContainer.new()
	lvl_badge.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.INK, ScrapbookStyle.GOLD, 2, 6, 14, 6, true))
	_level_lbl = ScrapbookStyle.make_label("I-1 · The Torn Threshold", 15, ScrapbookStyle.CREAM)
	lvl_badge.add_child(_level_lbl)
	top_bar.add_child(lvl_badge)

	var turn_badge := PanelContainer.new()
	turn_badge.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.PARCHMENT, ScrapbookStyle.INK, 2, 6, 12, 6, true))
	_turn_lbl = ScrapbookStyle.make_label("TURN 1", 14, ScrapbookStyle.INK)
	turn_badge.add_child(_turn_lbl)
	top_bar.add_child(turn_badge)

	# Plain-English live action feed / tooltip bar inline in top_bar (zero overlap with enemies!)
	var feed_panel := PanelContainer.new()
	feed_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	feed_panel.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(Color(0.95, 0.91, 0.82, 0.92), ScrapbookStyle.INK_SOFT, 1, 5, 10, 4, false))
	feed_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(feed_panel)
	_feed_lbl = ScrapbookStyle.make_label("Tap any seal or card '?' to recall what it does.", 12, ScrapbookStyle.INK_SOFT)
	_feed_lbl.clip_text = true
	_feed_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	feed_panel.add_child(_feed_lbl)

	var codex_btn := Button.new()
	codex_btn.text = "JOURNAL"
	codex_btn.custom_minimum_size = Vector2(104, 36)
	ScrapbookStyle.style_button(codex_btn, ScrapbookStyle.PARCHMENT, ScrapbookStyle.CREAM, ScrapbookStyle.INK, ScrapbookStyle.INK, 6, 12, 5)
	codex_btn.pressed.connect(func() -> void:
		AudioManager.play("page_turn", -6.0)
		codex_requested.emit()
	)
	top_bar.add_child(codex_btn)

	var menu_btn := Button.new()
	menu_btn.text = "TITLE"
	menu_btn.custom_minimum_size = Vector2(84, 36)
	ScrapbookStyle.style_button(menu_btn, ScrapbookStyle.PARCHMENT_DARK, ScrapbookStyle.PARCHMENT, ScrapbookStyle.INK, ScrapbookStyle.INK, 6, 12, 5)
	menu_btn.pressed.connect(func() -> void:
		AudioManager.play("card_tap", -6.0)
		menu_requested.emit()
	)
	top_bar.add_child(menu_btn)

	# === CENTER CUTOUT ARENA ===
	# Left: Player Cutout + drop shadow + tape
	var player_stage := Control.new()
	player_stage.anchor_left = 0.04
	player_stage.anchor_top = 0.12
	player_stage.anchor_right = 0.28
	player_stage.anchor_bottom = 0.56
	player_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arena_root.add_child(player_stage)

	_player_shadow = TextureRect.new()
	_player_shadow.set_anchors_preset(Control.PRESET_FULL_RECT)
	_player_shadow.offset_left = 12
	_player_shadow.offset_top = 12
	_player_shadow.offset_right = 4
	_player_shadow.offset_bottom = 4
	_player_shadow.texture = load("res://assets/art/player_cutout.png")
	_player_shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_player_shadow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_player_shadow.modulate = Color(0.08, 0.05, 0.03, 0.38)
	_player_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	player_stage.add_child(_player_shadow)

	_player_cutout = TextureRect.new()
	_player_cutout.set_anchors_preset(Control.PRESET_FULL_RECT)
	_player_cutout.texture = load("res://assets/art/player_cutout.png")
	_player_cutout.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_player_cutout.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_player_cutout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	player_stage.add_child(_player_cutout)

	var p_tape := ScrapbookStyle.make_tape(Vector2(50, 14), -10.0)
	p_tape.position = Vector2(115, -4)
	player_stage.add_child(p_tape)

	# Center-Right: Enemies HBox
	_enemies_box = HBoxContainer.new()
	_enemies_box.anchor_left = 0.32
	_enemies_box.anchor_top = 0.08
	_enemies_box.anchor_right = 0.96
	_enemies_box.anchor_bottom = 0.555
	_enemies_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_enemies_box.add_theme_constant_override("separation", 28)
	_enemies_box.mouse_filter = Control.MOUSE_FILTER_PASS
	_arena_root.add_child(_enemies_box)

	# === MIDDLE STATUS RIBBON (HP, Clarity, Ward, Might, Ink + Action Hint) ===
	var mid_bar := PanelContainer.new()
	mid_bar.anchor_left = 0.025
	mid_bar.anchor_top = 0.562
	mid_bar.anchor_right = 0.975
	mid_bar.anchor_bottom = 0.652
	mid_bar.offset_left = 0
	mid_bar.offset_top = 0
	mid_bar.offset_right = 0
	mid_bar.offset_bottom = 0
	mid_bar.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.PARCHMENT, ScrapbookStyle.INK, 2, 7, 14, 6, true))
	add_child(mid_bar)

	var mh := HBoxContainer.new()
	mh.add_theme_constant_override("separation", 14)
	mh.alignment = BoxContainer.ALIGNMENT_CENTER
	mid_bar.add_child(mh)

	# HP bar cluster
	var hp_v := VBoxContainer.new()
	hp_v.custom_minimum_size = Vector2(170, 0)
	hp_v.add_theme_constant_override("separation", 2)
	mh.add_child(hp_v)
	_hp_lbl = ScrapbookStyle.make_label("HP 48/48", 12, ScrapbookStyle.INK)
	hp_v.add_child(_hp_lbl)
	_hp_bar = ProgressBar.new()
	_hp_bar.custom_minimum_size = Vector2(0, 14)
	_hp_bar.show_percentage = false
	_hp_bar.add_theme_stylebox_override("background", ScrapbookStyle.make_paper_box(Color("3B2D22"), ScrapbookStyle.INK, 1, 4, 0, 0, false))
	_hp_bar.add_theme_stylebox_override("fill", ScrapbookStyle.make_paper_box(ScrapbookStyle.CRIMSON, ScrapbookStyle.INK, 0, 3, 0, 0, false))
	hp_v.add_child(_hp_bar)

	# Clarity bar cluster
	var cl_v := VBoxContainer.new()
	cl_v.custom_minimum_size = Vector2(150, 0)
	cl_v.add_theme_constant_override("separation", 2)
	mh.add_child(cl_v)
	_clarity_lbl = ScrapbookStyle.make_label("CLARITY 12/12", 12, ScrapbookStyle.DREAD)
	cl_v.add_child(_clarity_lbl)
	_clarity_bar = ProgressBar.new()
	_clarity_bar.custom_minimum_size = Vector2(0, 14)
	_clarity_bar.show_percentage = false
	_clarity_bar.add_theme_stylebox_override("background", ScrapbookStyle.make_paper_box(Color("2B2233"), ScrapbookStyle.INK, 1, 4, 0, 0, false))
	_clarity_bar.add_theme_stylebox_override("fill", ScrapbookStyle.make_paper_box(ScrapbookStyle.TEAL_BRIGHT, ScrapbookStyle.INK, 0, 3, 0, 0, false))
	cl_v.add_child(_clarity_bar)

	# Ward, Might, Bleed & Ink pills (ALL tappable for instant plain-English tooltips!)
	var w_pill := PanelContainer.new()
	w_pill.add_theme_stylebox_override("panel", ScrapbookStyle.make_seal_box(ScrapbookStyle.BRASS, 10, 12, 4))
	_ward_lbl = ScrapbookStyle.make_label("WARD 0", 13, ScrapbookStyle.CREAM)
	w_pill.add_child(_ward_lbl)
	_bind_tip(w_pill, "WARD: Temporary shield blocking incoming damage before HP. Resets next turn.")
	mh.add_child(w_pill)

	var m_pill := PanelContainer.new()
	m_pill.add_theme_stylebox_override("panel", ScrapbookStyle.make_seal_box(ScrapbookStyle.GOLD, 10, 12, 4))
	_might_lbl = ScrapbookStyle.make_label("MIGHT +0", 13, ScrapbookStyle.INK)
	m_pill.add_child(_might_lbl)
	_bind_tip(m_pill, "MIGHT: Bonus damage added to EVERY hit of your NEXT attack card! Great with Paper Cut Flurry.")
	mh.add_child(m_pill)

	_bleed_pill = PanelContainer.new()
	_bleed_pill.add_theme_stylebox_override("panel", ScrapbookStyle.make_seal_box(Color("7A1E24"), 10, 10, 4))
	_bleed_lbl = ScrapbookStyle.make_label("BLD 0", 12, ScrapbookStyle.CREAM)
	_bleed_pill.add_child(_bleed_lbl)
	_bleed_pill.visible = false
	_bind_tip(_bleed_pill, "BLEED: You lose this much HP at End Turn, then it drops by 1. Cure with Binding Salve!")
	mh.add_child(_bleed_pill)

	# Ink orb badge
	var ink_pill := PanelContainer.new()
	ink_pill.add_theme_stylebox_override("panel", ScrapbookStyle.make_seal_box(ScrapbookStyle.INK, 14, 14, 4))
	_ink_lbl = ScrapbookStyle.make_label("INK 3/3", 15, ScrapbookStyle.TEAL_BRIGHT)
	ink_pill.add_child(_ink_lbl)
	_bind_tip(ink_pill, "INK: Energy per turn to play cards. Refills to 3 each turn when you END TURN.")
	mh.add_child(ink_pill)

	_bind_tip(hp_v, "HP: Your health. Survive all 3 Stages! Ward absorbs damage before HP.")
	_bind_tip(cl_v, "CLARITY: Your sanity. Dread lowers it. At 0 you are FRAYED (+30% incoming damage!).")

	_hint_lbl = ScrapbookStyle.make_label("Tap a Sigil to select", 13, ScrapbookStyle.INK_SOFT)
	_hint_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mh.add_child(_hint_lbl)

	# Explicit Cast button for one-tap mobile clarity
	_play_btn = Button.new()
	_play_btn.text = "CAST SIGIL"
	_play_btn.custom_minimum_size = Vector2(126, 36)
	ScrapbookStyle.style_button(_play_btn, ScrapbookStyle.CRIMSON, ScrapbookStyle.CRIMSON_BRIGHT, ScrapbookStyle.CREAM, ScrapbookStyle.INK, 6, 12, 6)
	_play_btn.pressed.connect(_on_cast_button_pressed)
	mh.add_child(_play_btn)

	# === BOTTOM HAND + PILES + END TURN ===
	var bot_row := HBoxContainer.new()
	bot_row.anchor_left = 0.02
	bot_row.anchor_top = 0.665
	bot_row.anchor_right = 0.98
	bot_row.anchor_bottom = 0.982
	bot_row.add_theme_constant_override("separation", 10)
	add_child(bot_row)

	# Left pile column (Folio Draw + Shredded Level)
	var left_piles := VBoxContainer.new()
	left_piles.custom_minimum_size = Vector2(118, 0)
	left_piles.alignment = BoxContainer.ALIGNMENT_CENTER
	left_piles.add_theme_constant_override("separation", 10)
	bot_row.add_child(left_piles)

	_draw_btn = Button.new()
	_draw_btn.custom_minimum_size = Vector2(116, 60)
	_draw_btn.add_theme_font_size_override("font_size", 12)
	ScrapbookStyle.style_button(_draw_btn, ScrapbookStyle.TEAL, ScrapbookStyle.TEAL_BRIGHT, ScrapbookStyle.CREAM, ScrapbookStyle.INK, 7, 8, 6)
	_draw_btn.pressed.connect(func() -> void: _open_pile("FOLIO DRAW", _state.draw_pile, "Untorn Sigils waiting to be drawn this level."))
	left_piles.add_child(_draw_btn)

	_shred_btn = Button.new()
	_shred_btn.custom_minimum_size = Vector2(116, 60)
	_shred_btn.add_theme_font_size_override("font_size", 12)
	ScrapbookStyle.style_button(_shred_btn, Color("5C3A2E"), Color("784D3E"), ScrapbookStyle.CREAM, ScrapbookStyle.INK, 7, 8, 6)
	_shred_btn.pressed.connect(func() -> void: _open_pile("SHREDDED", _state.shredded_level, "Torn during this level. Cannot be drawn again until the fight ends (or mended with Thread & Needle)."))
	left_piles.add_child(_shred_btn)

	# Center fanned hand scroll area
	var hand_holder := Control.new()
	hand_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bot_row.add_child(hand_holder)

	_hand_box = HBoxContainer.new()
	_hand_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hand_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_hand_box.add_theme_constant_override("separation", 10)
	hand_holder.add_child(_hand_box)

	# Right column (Stage Ash pile + End Turn wax seal)
	var right_piles := VBoxContainer.new()
	right_piles.custom_minimum_size = Vector2(130, 0)
	right_piles.alignment = BoxContainer.ALIGNMENT_CENTER
	right_piles.add_theme_constant_override("separation", 12)
	bot_row.add_child(right_piles)

	_ash_btn = Button.new()
	_ash_btn.custom_minimum_size = Vector2(126, 56)
	_ash_btn.add_theme_font_size_override("font_size", 12)
	ScrapbookStyle.style_button(_ash_btn, ScrapbookStyle.DREAD, ScrapbookStyle.DREAD.lightened(0.18), ScrapbookStyle.GOLD_BRIGHT, ScrapbookStyle.GOLD, 7, 8, 6)
	_ash_btn.pressed.connect(func() -> void: _open_pile("STAGE ASH", _state.ash_stage, "Elder Sigils burned to Ash. Gone for ALL remaining levels of Stage I unless stitched at a sanctuary!"))
	right_piles.add_child(_ash_btn)

	_end_turn_btn = Button.new()
	_end_turn_btn.text = "END\nTURN"
	_end_turn_btn.custom_minimum_size = Vector2(126, 86)
	_end_turn_btn.add_theme_font_size_override("font_size", 17)
	ScrapbookStyle.style_button(_end_turn_btn, ScrapbookStyle.CRIMSON, ScrapbookStyle.CRIMSON_BRIGHT, ScrapbookStyle.CREAM, ScrapbookStyle.GOLD_BRIGHT, 18, 12, 8)
	_end_turn_btn.pressed.connect(_on_end_turn_pressed)
	right_piles.add_child(_end_turn_btn)

	# === FLOATING BANNER (Level intro / Boss Phase 2 / Turn notice) ===
	_banner_panel = PanelContainer.new()
	_banner_panel.anchor_left = 0.25
	_banner_panel.anchor_top = 0.11
	_banner_panel.anchor_right = 0.75
	_banner_panel.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.INK, ScrapbookStyle.GOLD_BRIGHT, 3, 10, 24, 10, true))
	_banner_panel.z_index = 80
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.visible = false
	add_child(_banner_panel)

	_banner_lbl = ScrapbookStyle.make_label("", 22, ScrapbookStyle.CREAM)
	_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner_panel.add_child(_banner_lbl)


func _rebuild_enemies() -> void:
	for ch in _enemies_box.get_children():
		ch.queue_free()
	_enemy_widgets.clear()
	var is_boss_layout: bool = _state.enemies.size() == 1 and bool(_state.enemies[0].get("is_boss", false))
	for i in range(_state.enemies.size()):
		var w := EnemyCutoutWidget.new()
		w.setup(_state.enemies[i], i, is_boss_layout)
		w.enemy_clicked.connect(_on_enemy_clicked)
		w.intent_info_requested.connect(_show_tip)
		_enemies_box.add_child(w)
		_enemy_widgets.append(w)
	var living: Array[int] = _state.living_enemy_indices()
	_selected_enemy_idx = living[0] if not living.is_empty() else 0


func _refresh_all() -> void:
	var lvl: Dictionary = GameDatabase.get_level(_state.current_level_index)
	_level_lbl.text = "%s · %s" % [str(lvl["code"]), str(lvl["title"])]
	_turn_lbl.text = "TURN %d" % _state.turn_number

	_hp_bar.max_value = _state.player_max_hp
	_hp_bar.value = _state.player_hp
	_hp_lbl.text = "HP  %d / %d" % [_state.player_hp, _state.player_max_hp]

	_clarity_bar.max_value = _state.player_max_clarity
	_clarity_bar.value = _state.player_clarity
	_clarity_lbl.text = ("FRAYED! +30% DMG" if _state.is_player_frayed() else ("CLARITY  %d / %d" % [_state.player_clarity, _state.player_max_clarity]))
	_clarity_lbl.add_theme_color_override("font_color", ScrapbookStyle.CRIMSON if _state.is_player_frayed() else ScrapbookStyle.DREAD)

	_ward_lbl.text = "WARD %d" % _state.player_ward
	_might_lbl.text = "MIGHT +%d" % _state.player_might
	_bleed_pill.visible = _state.player_bleed > 0
	_bleed_lbl.text = "BLD %d" % _state.player_bleed
	_ink_lbl.text = "INK %d/%d" % [_state.player_ink, _state.player_max_ink]

	_draw_btn.text = "FOLIO\n%d LEFT" % (_state.draw_pile.size() + _state.discard_pile.size())
	_shred_btn.text = "SHREDDED\n%d TORN" % _state.shredded_level.size()
	_ash_btn.text = "STAGE ASH\n%d BURNED" % _state.ash_stage.size()

	# Keep selected target valid
	var living: Array[int] = _state.living_enemy_indices()
	if not living.is_empty() and not living.has(_selected_enemy_idx):
		_selected_enemy_idx = living[0]

	var needs_enemy_target: bool = false
	if _selected_hand_idx >= 0 and _selected_hand_idx < _state.hand.size():
		needs_enemy_target = str(_state.hand[_selected_hand_idx].get("target", "SELF")) == "ENEMY"

	for i in range(_enemy_widgets.size()):
		if i < _state.enemies.size():
			_enemy_widgets[i].refresh(_state.enemies[i], needs_enemy_target and i == _selected_enemy_idx)

	# Rebuild hand cards cleanly
	for ch in _hand_box.get_children():
		ch.queue_free()
	for i in range(_state.hand.size()):
		var cdata: Dictionary = _state.hand[i]
		var playable: bool = _state.can_play_card(i) and not _busy
		var cw := CardWidget.new()
		cw.setup(cdata, i, playable, i == _selected_hand_idx)
		cw.card_clicked.connect(_on_card_clicked)
		cw.lore_requested.connect(_on_card_lore_requested)
		_hand_box.add_child(cw)
		if i == _selected_hand_idx:
			cw.play_select_pop(1.06)

	var can_cast: bool = _selected_hand_idx >= 0 and _selected_hand_idx < _state.hand.size() and _state.can_play_card(_selected_hand_idx) and not _busy
	_play_btn.disabled = not can_cast
	_end_turn_btn.disabled = _busy

	if _selected_hand_idx >= 0 and _selected_hand_idx < _state.hand.size():
		var sc: Dictionary = _state.hand[_selected_hand_idx]
		if str(sc.get("target", "SELF")) == "ENEMY" and _state.living_enemy_indices().size() > 1:
			_hint_lbl.text = "Tap enemy or CAST SIGIL"
		else:
			_hint_lbl.text = "Tap again or CAST SIGIL"
	else:
		_hint_lbl.text = "Tap a Sigil to select"


func _on_card_clicked(idx: int) -> void:
	if _busy:
		return
	if not _state.can_play_card(idx):
		AudioManager.play("card_tap", -8.0, 0.04)
		Juice.spawn_popup(self, Vector2(640, 420), "NOT ENOUGH INK", ScrapbookStyle.TEAL_BRIGHT, 22, 42.0)
		return
	if _selected_hand_idx == idx:
		_cast_selected_card()
	else:
		AudioManager.play("card_tap", -6.0)
		Juice.vibrate(14)
		_selected_hand_idx = idx
		_refresh_all()


func _on_enemy_clicked(slot_idx: int) -> void:
	if _busy:
		return
	_selected_enemy_idx = slot_idx
	if _selected_hand_idx >= 0 and _selected_hand_idx < _state.hand.size():
		var sc: Dictionary = _state.hand[_selected_hand_idx]
		if str(sc.get("target", "SELF")) == "ENEMY" and _state.can_play_card(_selected_hand_idx):
			_cast_selected_card()
			return
	AudioManager.play("card_tap", -7.0)
	_refresh_all()


func _on_cast_button_pressed() -> void:
	if _busy or _selected_hand_idx < 0:
		return
	_cast_selected_card()


func _cast_selected_card() -> void:
	if _selected_hand_idx < 0 or _selected_hand_idx >= _state.hand.size():
		return
	var card_preview: Dictionary = _state.hand[_selected_hand_idx]
	var accent: Color = ScrapbookStyle.category_color(str(card_preview.get("category", "ATTACK")))
	var wear: String = str(card_preview.get("wear", "LEVEL"))

	# Spawn paper-tear burst at hand center
	var hand_pos := Vector2(640, 560)
	if _selected_hand_idx < _hand_box.get_child_count():
		var cw_node: Control = _hand_box.get_child(_selected_hand_idx)
		hand_pos = cw_node.global_position + cw_node.size * 0.5

	var res: Dictionary = _state.play_card(_selected_hand_idx, _selected_enemy_idx)
	_selected_hand_idx = -1
	if not bool(res.get("ok", false)):
		_refresh_all()
		return

	# Tactile tear SFX + particles + haptics!
	if wear == "STAGE":
		AudioManager.play("stage_tear", -2.5)
		Juice.spawn_paper_tear(self, hand_pos, accent, true)
		Juice.spawn_popup(self, hand_pos + Vector2(0, -40), "TORN TO ASH!", ScrapbookStyle.GOLD_BRIGHT, 26, 75.0)
		Juice.hitstop(get_tree(), 0.06, 0.08)
		Juice.vibrate(65)
		_add_shake(0.55)
	elif wear == "LEVEL":
		AudioManager.play("paper_tear", -4.5)
		Juice.spawn_paper_tear(self, hand_pos, accent, false)
		Juice.spawn_popup(self, hand_pos + Vector2(0, -34), "TORN", ScrapbookStyle.CREAM, 20, 52.0)
		Juice.vibrate(32)
	else:
		AudioManager.play("card_tap", -4.0)
		Juice.vibrate(20)

	# Process visual feedback & plain-English live feed for every combat event
	var events: Array = res.get("events", [])
	var feed_parts: Array[String] = []
	var player_pos := _player_cutout.global_position + _player_cutout.size * 0.5
	for ev in events:
		match str(ev.get("type", "")):
			"player_ward":
				AudioManager.play("ward", -5.0)
				Juice.spawn_burst(self, player_pos, ScrapbookStyle.BRASS_BRIGHT, 14, 70, 200, 120, 4, 8, 0.55)
				Juice.spawn_popup(self, player_pos + Vector2(0, -30), "+%d WARD" % int(ev["amount"]), ScrapbookStyle.BRASS_BRIGHT, 24)
				feed_parts.append("+%d Ward" % int(ev["amount"]))
			"player_heal":
				AudioManager.play("support", -5.0)
				Juice.spawn_popup(self, player_pos + Vector2(0, -56), "+%d HP" % int(ev["amount"]), ScrapbookStyle.TEAL_BRIGHT, 24)
				feed_parts.append("+%d HP" % int(ev["amount"]))
			"player_cure_bleed":
				AudioManager.play("support", -4.5)
				Juice.spawn_popup(self, player_pos + Vector2(20, -30), "BLEED CURED!", ScrapbookStyle.TEAL_BRIGHT, 22)
				feed_parts.append("Bleed cured")
			"player_clarity":
				AudioManager.play("support", -5.5)
				Juice.spawn_popup(self, player_pos + Vector2(20, -80), "+%d CLARITY" % int(ev["amount"]), ScrapbookStyle.GOLD_BRIGHT, 22)
				feed_parts.append("+%d Clarity" % int(ev["amount"]))
			"player_might":
				Juice.spawn_popup(self, player_pos + Vector2(-10, -10), "+%d MIGHT" % int(ev["amount"]), ScrapbookStyle.GOLD_BRIGHT, 22)
				feed_parts.append("+%d Might" % int(ev["amount"]))
			"player_ink":
				AudioManager.play("support", -5.0)
				Juice.spawn_popup(self, player_pos + Vector2(0, 20), "+%d INK" % int(ev["amount"]), ScrapbookStyle.TEAL_BRIGHT, 24)
				feed_parts.append("+%d Ink" % int(ev["amount"]))
			"mended":
				AudioManager.play("support", -4.0)
				Juice.spawn_popup(self, hand_pos + Vector2(0, -70), "MENDED: %s" % str(ev["card_name"]), ScrapbookStyle.TEAL_BRIGHT, 22)
				feed_parts.append("Mended %s" % str(ev["card_name"]))
			"enemy_hit":
				var ei: int = int(ev["idx"])
				var epos := _get_enemy_center(ei)
				var dmg: int = int(ev["damage"])
				if dmg > 0:
					AudioManager.play("hit_heavy" if dmg >= 10 else "hit_light", -3.0)
					Juice.spawn_burst(self, epos, ScrapbookStyle.CRIMSON_BRIGHT, 18 if dmg >= 10 else 11, 100, 300, 480, 4, 9, 0.58)
					Juice.spawn_popup(self, epos, "-%d" % dmg, ScrapbookStyle.CRIMSON_BRIGHT, 34 if dmg >= 10 else 28)
					_add_shake(0.42 if dmg >= 10 else 0.20)
					if dmg >= 10:
						Juice.hitstop(get_tree(), 0.048, 0.08)
					if ei < _enemy_widgets.size():
						_enemy_widgets[ei].play_hit_recoil()
					feed_parts.append("Hit %s for %d" % [str(ev.get("name", "foe")), dmg])
				else:
					Juice.spawn_popup(self, epos, "BLOCKED", ScrapbookStyle.BRASS_BRIGHT, 22)
					feed_parts.append("%s blocked" % str(ev.get("name", "foe")))
				if bool(ev.get("died", false)):
					Juice.spawn_paper_tear(self, epos, ScrapbookStyle.INK, true)
					Juice.spawn_popup(self, epos + Vector2(0, -45), "SHREDDED!", ScrapbookStyle.GOLD_BRIGHT, 28, 84.0)
					feed_parts.append("DEFEATED!")
			"enemy_status":
				var si: int = int(ev["idx"])
				var spos := _get_enemy_center(si)
				Juice.spawn_popup(self, spos + Vector2(20, -28), "+%d %s" % [int(ev["amount"]), str(ev["status"])], ScrapbookStyle.DREAD.lightened(0.4), 20)
				feed_parts.append("+%d %s" % [int(ev["amount"]), str(ev["status"])])

	if not feed_parts.is_empty():
		_show_tip("%s → %s" % [str(card_preview.get("name", "Sigil")), ", ".join(feed_parts)])

	# Boss Phase 2 dramatic shift (dynamic name for ALL 3 Stage Bosses!)
	if bool(res.get("phase2_triggered", false)):
		AudioManager.play("phase_shift", -1.5)
		Juice.hitstop(get_tree(), 0.09, 0.05)
		Juice.vibrate(120)
		_add_shake(0.95)
		var bpos := _get_enemy_center(0)
		Juice.spawn_paper_tear(self, bpos, ScrapbookStyle.GOLD_BRIGHT, true)
		Juice.spawn_burst(self, bpos, ScrapbookStyle.TEAL_BRIGHT, 28, 120, 380, 200, 5, 11, 0.9)
		if not _enemy_widgets.is_empty():
			_enemy_widgets[0].play_phase2_flash()
		var p2_title: String = str(_state.enemies[0].get("name", "PHASE II")).to_upper()
		_show_banner("PHASE II: %s\n%s" % [p2_title, str(res.get("phase2_line", ""))], ScrapbookStyle.CRIMSON, 2.8)

	_refresh_all()

	if _state.is_battle_won():
		_busy = true
		_refresh_all()
		AudioManager.play("victory", -4.0)
		_show_banner("ENCOUNTER CLEARED", ScrapbookStyle.TEAL, 1.4)
		get_tree().create_timer(1.25).timeout.connect(func() -> void:
			battle_won.emit()
		)


func _on_end_turn_pressed() -> void:
	if _busy:
		return
	_busy = true
	_selected_hand_idx = -1
	AudioManager.play("page_turn", -4.0)
	Juice.vibrate(24)
	_refresh_all()

	var actions: Array[Dictionary] = _state.end_turn()
	var player_pos := _player_cutout.global_position + _player_cutout.size * 0.5

	var delay_step: float = 0.0
	for act in actions:
		var atype: String = str(act.get("type", ""))
		var ei: int = int(act.get("idx", 0))
		get_tree().create_timer(delay_step).timeout.connect(func() -> void:
			if not is_instance_valid(self):
				return
			match atype:
				"player_bleed_tick":
					Juice.spawn_popup(self, player_pos + Vector2(0, -16), "BLEED -%d" % int(act["damage"]), Color("C8373B"), 24)
					_show_tip("Your Bleed dealt %d HP damage!" % int(act["damage"]))
					_flash_player()
				"enemy_hit":
					if str(act.get("source", "")) == "BLEED":
						var bpos := _get_enemy_center(ei)
						Juice.spawn_popup(self, bpos, "BLEED -%d" % int(act["damage"]), ScrapbookStyle.CRIMSON_BRIGHT, 22)
						if ei < _enemy_widgets.size():
							_enemy_widgets[ei].play_hit_recoil()
						_show_tip("%s bled for %d dmg." % [str(act.get("name", "Enemy")), int(act["damage"])])
						if bool(act.get("phase2", false)):
							AudioManager.play("phase_shift", -1.5)
							Juice.vibrate(120)
							_add_shake(0.95)
							Juice.spawn_paper_tear(self, bpos, ScrapbookStyle.GOLD_BRIGHT, true)
							Juice.spawn_burst(self, bpos, ScrapbookStyle.TEAL_BRIGHT, 28, 120, 380, 200, 5, 11, 0.9)
							if ei < _enemy_widgets.size():
								_enemy_widgets[ei].play_phase2_flash()
							var p2_title: String = str(act.get("name", "PHASE II")).to_upper()
							_show_banner("PHASE II: %s\n%s" % [p2_title, str(act.get("phase2_line", ""))], ScrapbookStyle.CRIMSON, 2.8)
				"enemy_ward":
					var wpos := _get_enemy_center(ei)
					AudioManager.play("ward", -7.0)
					Juice.spawn_popup(self, wpos, "+%d WARD" % int(act["amount"]), ScrapbookStyle.BRASS_BRIGHT, 22)
					_show_tip("%s gained %d Ward." % [str(act.get("name", "Enemy")), int(act["amount"])])
				"enemy_might":
					var mpos := _get_enemy_center(ei)
					Juice.spawn_popup(self, mpos + Vector2(0, -28), "MGT +%d" % int(act["amount"]), ScrapbookStyle.GOLD_BRIGHT, 20)
					_show_tip("%s gained +%d Might (stronger attacks!)." % [str(act.get("name", "Enemy")), int(act["amount"])])
				"player_hit":
					if ei < _enemy_widgets.size():
						_enemy_widgets[ei].play_lunge()
					var dmg: int = int(act["damage"])
					var blk: int = int(act["blocked"])
					if dmg > 0:
						AudioManager.play("hit_heavy", -3.0)
						Juice.vibrate(52)
						_add_shake(0.45)
						Juice.spawn_burst(self, player_pos, ScrapbookStyle.CRIMSON, 16, 90, 260, 460, 4, 8, 0.55)
						Juice.spawn_popup(self, player_pos, "-%d" % dmg, ScrapbookStyle.CRIMSON_BRIGHT, 32)
						_show_tip("%s hit you for %d HP (Ward blocked %d)." % [str(act.get("name", "Enemy")), dmg, blk])
						_flash_player()
					else:
						AudioManager.play("ward", -5.0)
						Juice.spawn_popup(self, player_pos, "WARDED!", ScrapbookStyle.BRASS_BRIGHT, 24)
						_show_tip("Your Ward blocked %d dmg from %s!" % [blk, str(act.get("name", "Enemy"))])
				"player_bleed_add":
					Juice.spawn_popup(self, player_pos + Vector2(-24, -40), "+%d BLEED" % int(act["amount"]), Color("A9282B"), 22)
					_show_tip("%s inflicted %d Bleed on you!" % [str(act.get("name", "Enemy")), int(act["amount"])])
				"player_dread":
					AudioManager.play("dread", -5.0)
					Juice.vibrate(40)
					Juice.spawn_popup(self, player_pos + Vector2(0, -48), "DREAD -%d" % int(act["amount"]), ScrapbookStyle.DREAD.lightened(0.45), 24)
					_show_tip("%s drained %d Clarity (Dread)!" % [str(act.get("name", "Enemy")), int(act["amount"])])
		)
		delay_step += 0.24

	get_tree().create_timer(maxf(0.35, delay_step + 0.15)).timeout.connect(func() -> void:
		if not is_instance_valid(self):
			return
		_busy = false
		_refresh_all()
		if _state.is_battle_won():
			_busy = true
			AudioManager.play("victory", -4.0)
			_show_banner("ENCOUNTER CLEARED", ScrapbookStyle.TEAL, 1.4)
			get_tree().create_timer(1.2).timeout.connect(func() -> void: battle_won.emit())
		elif _state.is_battle_lost():
			_busy = true
			AudioManager.play("defeat", -4.0)
			_show_banner("YOUR FOLIO TORE OPEN", ScrapbookStyle.CRIMSON, 1.6)
			get_tree().create_timer(1.35).timeout.connect(func() -> void: battle_lost.emit())
	)


func _flash_player() -> void:
	if not is_instance_valid(_player_cutout):
		return
	var tw := create_tween()
	_player_cutout.modulate = Color(1.9, 0.5, 0.45, 1.0)
	tw.set_parallel(true)
	tw.tween_property(_player_cutout, "modulate", Color.WHITE, 0.28)
	tw.tween_property(_player_cutout, "offset_left", -14.0, 0.06)
	tw.chain().tween_property(_player_cutout, "offset_left", 0.0, 0.16).set_trans(Tween.TRANS_ELASTIC)


func _get_enemy_center(idx: int) -> Vector2:
	if idx >= 0 and idx < _enemy_widgets.size() and is_instance_valid(_enemy_widgets[idx]):
		return _enemy_widgets[idx].global_position + _enemy_widgets[idx].size * Vector2(0.5, 0.42)
	return Vector2(820, 260)


func _add_shake(amount: float) -> void:
	_shake_trauma = clampf(_shake_trauma + amount, 0.0, 1.0)


func _show_banner(text: String, bg_col: Color, duration: float) -> void:
	_banner_lbl.text = text
	_banner_panel.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(bg_col, ScrapbookStyle.GOLD_BRIGHT, 3, 10, 24, 12, true))
	_banner_panel.visible = true
	_banner_panel.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_banner_panel, "modulate:a", 1.0, 0.18)
	tw.tween_interval(duration)
	tw.tween_property(_banner_panel, "modulate:a", 0.0, 0.35)
	tw.tween_callback(func() -> void:
		if is_instance_valid(_banner_panel):
			_banner_panel.visible = false
	)


func _open_pile(title: String, cards: Array[Dictionary], subtitle: String) -> void:
	AudioManager.play("page_turn", -6.0)
	var modal := CodexModal.new()
	modal.show_pile(title, cards, subtitle)
	modal_opened.emit(modal)


func _on_card_lore_requested(card_data: Dictionary) -> void:
	var modal := CodexModal.new()
	modal.show_card_lore(card_data)
	modal_opened.emit(modal)


func _bind_tip(node: Control, tip: String) -> void:
	node.mouse_filter = Control.MOUSE_FILTER_STOP
	node.mouse_default_cursor_shape = Control.CURSOR_HELP
	node.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			AudioManager.play("card_tap", -7.0)
			_show_tip(tip)
	)


func _show_tip(text: String) -> void:
	if is_instance_valid(_feed_lbl):
		_feed_lbl.text = text


func _process(delta: float) -> void:
	_time += delta * 1.8
	if is_instance_valid(_player_cutout):
		_player_cutout.pivot_offset = _player_cutout.size * 0.5
		_player_shadow.pivot_offset = _player_shadow.size * 0.5
		var sway: float = sin(_time) * (2.6 if _state.is_player_frayed() else 1.2)
		_player_cutout.rotation_degrees = sway
		_player_shadow.rotation_degrees = sway

	if _shake_trauma > 0.001:
		_shake_trauma = maxf(0.0, _shake_trauma - delta * 2.6)
		var mag: float = _shake_trauma * _shake_trauma * 18.0
		_arena_root.position = _arena_base_pos + Vector2(randf_range(-mag, mag), randf_range(-mag, mag))
	else:
		_arena_root.position = _arena_base_pos
