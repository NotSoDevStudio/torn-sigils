class_name CodexModal
extends ColorRect
## Deep Lore Folio & Pile Inspector modal.

signal closed

var _title_lbl: Label
var _list_box: VBoxContainer
var _mode: String = "CODEX"


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	color = Color(0.06, 0.04, 0.03, 0.78)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 120
	_build_ui()


func _build_ui() -> void:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(820, 500)
	card.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.CREAM, ScrapbookStyle.INK, 3, 10, 22, 18, true))
	center.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	card.add_child(v)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	v.add_child(header)

	_title_lbl = ScrapbookStyle.make_label("LORE CODEX", 24, ScrapbookStyle.INK)
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title_lbl)

	var close_btn := Button.new()
	close_btn.text = "CLOSE"
	ScrapbookStyle.style_button(close_btn, ScrapbookStyle.CRIMSON, ScrapbookStyle.CRIMSON_BRIGHT, ScrapbookStyle.CREAM, ScrapbookStyle.INK, 6, 16, 7)
	close_btn.pressed.connect(func() -> void:
		AudioManager.play("page_turn", -6.0)
		closed.emit()
		queue_free()
	)
	header.add_child(close_btn)

	var rule := ColorRect.new()
	rule.color = ScrapbookStyle.INK_SOFT
	rule.custom_minimum_size = Vector2(0, 2)
	v.add_child(rule)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 10)
	scroll.add_child(_list_box)


func show_codex() -> void:
	_title_lbl.text = "MY JOURNAL — NOTES & DISCOVERED CARDS"
	_clear_list()

	var sec1 := ScrapbookStyle.make_label("WHAT I'VE LEARNED SO FAR", 14, ScrapbookStyle.CRIMSON)
	_list_box.add_child(sec1)
	for entry in StoryData.LORE_CODEX:
		var unlocked: bool = SaveManager.is_lore_unlocked(str(entry["id"]))
		var box := PanelContainer.new()
		box.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.PARCHMENT if unlocked else Color("CDBFA7"), ScrapbookStyle.INK_SOFT, 1, 6, 14, 10, false))
		var bv := VBoxContainer.new()
		bv.add_theme_constant_override("separation", 4)
		box.add_child(bv)
		var hdr: String = ("%s  —  %s" % [entry["title"], entry["era"]]) if unlocked else ("%s  [UNREAD]" % entry["title"])
		bv.add_child(ScrapbookStyle.make_label(hdr, 16, ScrapbookStyle.INK if unlocked else ScrapbookStyle.INK_SOFT))
		var body_lbl := ScrapbookStyle.make_label(
			str(entry["body"]) if unlocked else "Continue playing Stage I and choose margin notes to unseal this page.",
			13,
			ScrapbookStyle.INK_SOFT
		)
		body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bv.add_child(body_lbl)
		_list_box.add_child(box)

	var sec2 := ScrapbookStyle.make_label("DISCOVERED SIGIL CARDS", 14, ScrapbookStyle.TEAL)
	_list_box.add_child(sec2)
	var disc: Array = SaveManager.data.get("discovered_cards", [])
	for cid in GameDatabase.CARDS.keys():
		var c: Dictionary = GameDatabase.CARDS[cid]
		var known: bool = disc.has(cid)
		var cbox := PanelContainer.new()
		var cat_col: Color = ScrapbookStyle.category_color(str(c["category"]))
		cbox.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.CREAM if known else Color("D0C2AA"), cat_col if known else ScrapbookStyle.INK_SOFT, 2, 6, 12, 8, false))
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 3)
		cbox.add_child(cv)
		cv.add_child(ScrapbookStyle.make_label(
			("%s  [%s · %s]" % [c["name"], c["category"], c["lore_author"]]) if known else "???  [UNDISCOVERED SIGIL]",
			15,
			ScrapbookStyle.INK
		))
		var cl := ScrapbookStyle.make_label(str(c["lore"]) if known else "Encounter or claim this card inside the Fold.", 12, ScrapbookStyle.INK_SOFT)
		cl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cv.add_child(cl)
		_list_box.add_child(cbox)


func show_card_lore(card_data: Dictionary) -> void:
	_title_lbl.text = "%s — SIGIL DOSSIER" % str(card_data.get("name", "Sigil")).to_upper()
	_clear_list()
	var cat_col: Color = ScrapbookStyle.category_color(str(card_data.get("category", "ATTACK")))
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.PARCHMENT, cat_col, 3, 8, 18, 16, false))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	box.add_child(v)
	v.add_child(ScrapbookStyle.make_label("CATEGORY: %s    |    INK COST: %d    |    WEAR: %s" % [
		str(card_data.get("category", "")),
		int(card_data.get("cost", 1)),
		str(card_data.get("wear", "LEVEL"))
	], 14, cat_col))
	var eff := ScrapbookStyle.make_label("Effect: " + str(card_data.get("short_desc", "")).replace("\n", " "), 18, ScrapbookStyle.INK)
	eff.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(eff)
	v.add_child(ScrapbookStyle.make_label("Attributed to: " + str(card_data.get("lore_author", "Unknown")), 14, ScrapbookStyle.CRIMSON))
	var lore := ScrapbookStyle.make_label("\"" + str(card_data.get("lore", "")) + "\"", 16, ScrapbookStyle.INK_SOFT)
	lore.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(lore)
	_list_box.add_child(box)


func show_pile(title: String, cards: Array[Dictionary], subtitle: String) -> void:
	_title_lbl.text = "%s (%d)" % [title, cards.size()]
	_clear_list()
	var sub := ScrapbookStyle.make_label(subtitle, 13, ScrapbookStyle.INK_SOFT)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_list_box.add_child(sub)
	if cards.is_empty():
		_list_box.add_child(ScrapbookStyle.make_label("This pile is empty.", 15, ScrapbookStyle.INK_SOFT))
		return
	for c in cards:
		var cat_col: Color = ScrapbookStyle.category_color(str(c.get("category", "ATTACK")))
		var box := PanelContainer.new()
		box.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.PARCHMENT, cat_col, 2, 6, 12, 8, false))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		box.add_child(h)
		var left := VBoxContainer.new()
		left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(left)
		left.add_child(ScrapbookStyle.make_label("%s  (%d Ink · %s)" % [str(c["name"]), int(c["cost"]), str(c["category"])], 15, ScrapbookStyle.INK))
		var desc := ScrapbookStyle.make_label(str(c["short_desc"]).replace("\n", " "), 12, ScrapbookStyle.INK_SOFT)
		left.add_child(desc)
		var wear_lbl := ScrapbookStyle.make_label(str(c.get("wear", "LEVEL")), 11, cat_col)
		h.add_child(wear_lbl)
		_list_box.add_child(box)


func _clear_list() -> void:
	for ch in _list_box.get_children():
		ch.queue_free()
