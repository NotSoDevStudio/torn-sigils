class_name CardWidget
extends PanelContainer
## Tactile paper-scrap Sigil Card widget with category wax seal, Ink cost, wear badge, and lore inspect.

signal card_clicked(index: int)
signal lore_requested(card_data: Dictionary)

var hand_index: int = -1
var card_data: Dictionary = {}
var is_selected: bool = false
var is_playable: bool = true
var _base_y: float = 0.0
var _accent: Color = ScrapbookStyle.CRIMSON
var _info_btn: Button
var _cost_lbl: Label
var _title_lbl: Label
var _desc_lbl: Label
var _wear_lbl: Label


func setup(data: Dictionary, idx: int, playable: bool, selected: bool) -> void:
	card_data = data
	hand_index = idx
	is_playable = playable
	is_selected = selected
	_accent = ScrapbookStyle.category_color(str(data.get("category", "ATTACK")))
	custom_minimum_size = Vector2(154, 194)
	size = Vector2(154, 194)
	pivot_offset = Vector2(77, 97)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if playable else Control.CURSOR_ARROW
	_build_ui()
	_refresh_visuals()


func _build_ui() -> void:
	for ch in get_children():
		ch.queue_free()

	var wear: String = str(card_data.get("wear", "LEVEL"))
	var paper_col: Color = ScrapbookStyle.CREAM
	if wear == "STAGE":
		paper_col = Color("F0E1BA")
	elif wear == "REUSABLE":
		paper_col = Color("DFD2B7")

	var border_col: Color = ScrapbookStyle.GOLD_BRIGHT if is_selected else (_accent if is_playable else ScrapbookStyle.INK_SOFT)
	var border_w: int = 4 if is_selected else 2
	add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(paper_col, border_col, border_w, 7, 8, 7, true))

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 5)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# Top row: Ink cost seal + Category pill + Lore ?
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 4)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top)

	var cost_panel := PanelContainer.new()
	cost_panel.add_theme_stylebox_override("panel", ScrapbookStyle.make_seal_box(ScrapbookStyle.INK, 14, 8, 2))
	cost_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cost_lbl = ScrapbookStyle.make_label(str(card_data.get("cost", 1)), 16, ScrapbookStyle.TEAL_BRIGHT if is_playable else Color("998E7D"))
	_cost_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cost_panel.add_child(_cost_lbl)
	top.add_child(cost_panel)

	var cat_panel := PanelContainer.new()
	cat_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cat_panel.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(_accent, ScrapbookStyle.INK, 1, 4, 4, 2, false))
	cat_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cat_lbl := ScrapbookStyle.make_label(ScrapbookStyle.category_label(str(card_data.get("category", "ATTACK"))), 10, ScrapbookStyle.CREAM)
	cat_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cat_panel.add_child(cat_lbl)
	top.add_child(cat_panel)

	_info_btn = Button.new()
	_info_btn.text = "?"
	_info_btn.custom_minimum_size = Vector2(24, 24)
	_info_btn.add_theme_font_size_override("font_size", 12)
	ScrapbookStyle.style_button(_info_btn, ScrapbookStyle.PARCHMENT, ScrapbookStyle.CREAM, ScrapbookStyle.INK, ScrapbookStyle.INK, 12, 3, 1)
	_info_btn.pressed.connect(func() -> void:
		AudioManager.play("page_turn", -6.0)
		lore_requested.emit(card_data)
	)
	top.add_child(_info_btn)

	# Title strip
	_title_lbl = ScrapbookStyle.make_label(str(card_data.get("name", "Sigil")), 14, ScrapbookStyle.INK)
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title_lbl.custom_minimum_size = Vector2(0, 34)
	_title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_title_lbl)

	# Decorative torn divider line
	var rule := ColorRect.new()
	rule.color = _accent
	rule.custom_minimum_size = Vector2(0, 2)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(rule)

	# Effect body
	var body_panel := PanelContainer.new()
	body_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_panel.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(Color(paper_col.r - 0.05, paper_col.g - 0.05, paper_col.b - 0.05, 1.0), Color(0.24, 0.18, 0.14, 0.35), 1, 4, 6, 6, false))
	body_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(body_panel)

	_desc_lbl = ScrapbookStyle.make_label(str(card_data.get("short_desc", "")), 13, ScrapbookStyle.INK)
	_desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_desc_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body_panel.add_child(_desc_lbl)

	# Wear / Tear footer pill
	var wear_text: String = "TEARS ON USE"
	var wear_col: Color = Color("5C3A2E")
	if wear == "STAGE":
		wear_text = "STAGE ASH"
		wear_col = ScrapbookStyle.CRIMSON
	elif wear == "REUSABLE":
		wear_text = "KEEP / REUSABLE"
		wear_col = ScrapbookStyle.TEAL

	var wear_bar := PanelContainer.new()
	wear_bar.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(wear_col, ScrapbookStyle.INK, 1, 3, 4, 2, false))
	wear_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wear_lbl = ScrapbookStyle.make_label(wear_text, 9, ScrapbookStyle.CREAM)
	_wear_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wear_bar.add_child(_wear_lbl)
	root.add_child(wear_bar)


func _refresh_visuals() -> void:
	if not is_playable:
		modulate = Color(0.76, 0.72, 0.66, 0.90)
	elif is_selected:
		modulate = Color(1.06, 1.04, 0.96, 1.0)
	else:
		modulate = Color.WHITE


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		card_clicked.emit(hand_index)


func play_select_pop(target_scale: float) -> void:
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(target_scale, target_scale), 0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
