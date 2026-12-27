class_name GuideModal
extends ColorRect
## Clear, visual 3-page Scrapbook Field Guide / Tutorial explaining Ink, Ward, Might, Clarity, Bleed, Exposed, and Tearing.

signal closed

var _page: int = 0
var _title_lbl: Label
var _body_box: VBoxContainer
var _page_lbl: Label
var _prev_btn: Button
var _next_btn: Button


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color = Color(0.06, 0.04, 0.03, 0.80)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 130
	_build_ui()
	_show_page()


func _build_ui() -> void:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(840, 495)
	card.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.CREAM, ScrapbookStyle.GOLD, 3, 12, 24, 18, true))
	center.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	card.add_child(v)

	var hdr := HBoxContainer.new()
	v.add_child(hdr)
	_title_lbl = ScrapbookStyle.make_label("FIELD GUIDE", 24, ScrapbookStyle.INK)
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(_title_lbl)

	var skip_btn := Button.new()
	skip_btn.text = "CLOSE"
	ScrapbookStyle.style_button(skip_btn, ScrapbookStyle.PARCHMENT_DARK, ScrapbookStyle.PARCHMENT, ScrapbookStyle.INK, ScrapbookStyle.INK, 6, 14, 6)
	skip_btn.pressed.connect(func() -> void:
		SaveManager.data["tutorial_seen"] = true
		SaveManager.save_data()
		closed.emit()
		queue_free()
	)
	hdr.add_child(skip_btn)

	var rule := ColorRect.new()
	rule.color = ScrapbookStyle.CRIMSON
	rule.custom_minimum_size = Vector2(0, 2)
	v.add_child(rule)

	_body_box = VBoxContainer.new()
	_body_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_box.add_theme_constant_override("separation", 10)
	v.add_child(_body_box)

	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 12)
	v.add_child(nav)

	_prev_btn = Button.new()
	_prev_btn.text = "◂ PREV"
	_prev_btn.custom_minimum_size = Vector2(120, 42)
	ScrapbookStyle.style_button(_prev_btn, ScrapbookStyle.PARCHMENT, ScrapbookStyle.CREAM, ScrapbookStyle.INK, ScrapbookStyle.INK, 6, 12, 6)
	_prev_btn.pressed.connect(func() -> void:
		_page = maxi(0, _page - 1)
		_show_page()
	)
	nav.add_child(_prev_btn)

	_page_lbl = ScrapbookStyle.make_label("1 / 3", 14, ScrapbookStyle.INK_SOFT)
	_page_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nav.add_child(_page_lbl)

	_next_btn = Button.new()
	_next_btn.text = "NEXT ▸"
	_next_btn.custom_minimum_size = Vector2(140, 42)
	ScrapbookStyle.style_button(_next_btn, ScrapbookStyle.CRIMSON, ScrapbookStyle.CRIMSON_BRIGHT, ScrapbookStyle.CREAM, ScrapbookStyle.INK, 6, 14, 6)
	_next_btn.pressed.connect(func() -> void:
		if _page < 2:
			_page += 1
			_show_page()
		else:
			SaveManager.data["tutorial_seen"] = true
			SaveManager.save_data()
			closed.emit()
			queue_free()
	)
	nav.add_child(_next_btn)


func _row(badge: String, badge_col: Color, desc: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.PARCHMENT, ScrapbookStyle.INK_SOFT, 1, 7, 12, 9, false))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	p.add_child(h)
	var b := PanelContainer.new()
	b.custom_minimum_size = Vector2(138, 0)
	b.add_theme_stylebox_override("panel", ScrapbookStyle.make_seal_box(badge_col, 8, 10, 5))
	var bl := ScrapbookStyle.make_label(badge, 13, ScrapbookStyle.CREAM)
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_child(bl)
	h.add_child(b)
	var dl := ScrapbookStyle.make_label(desc, 14, ScrapbookStyle.INK)
	dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(dl)
	return p


func _show_page() -> void:
	for ch in _body_box.get_children():
		ch.queue_free()
	_page_lbl.text = "%d / 3" % (_page + 1)
	_prev_btn.disabled = _page == 0
	_next_btn.text = "GOT IT — PLAY!" if _page == 2 else "NEXT ▸"

	match _page:
		0:
			_title_lbl.text = "FIELD GUIDE · 1. COMBAT BASICS"
			_body_box.add_child(_row("INK  3/3", ScrapbookStyle.INK, "Your energy per turn. Each card shows its Ink cost in the top-left circle. Ink refills to 3 every time you END TURN."))
			_body_box.add_child(_row("HOW TO CAST", ScrapbookStyle.CRIMSON, "Tap a card to select it, then tap an enemy (or tap the card again / CAST SIGIL). Unplayed cards cycle back safely."))
			_body_box.add_child(_row("ENEMY INTENT", ScrapbookStyle.DREAD, "The badge above every enemy shows its EXACT next move before you act (e.g. ATK 8, DREAD 2, BLD 2). Plan your Ward around it!"))
			_body_box.add_child(_row("TAP ANY STAT", ScrapbookStyle.TEAL, "Confused mid-fight? Tap HP, CLARITY, WARD, MIGHT, INK, or an enemy's badge anytime for a quick reminder!"))
		1:
			_title_lbl.text = "FIELD GUIDE · 2. KEY STATS & STATUSES"
			_body_box.add_child(_row("WARD", ScrapbookStyle.BRASS, "Temporary paper shield! Blocks incoming attack damage before your HP takes a hit. Resets to 0 at the start of your next turn."))
			_body_box.add_child(_row("MIGHT +X", ScrapbookStyle.GOLD, "Adds +X bonus damage to EVERY hit of your NEXT attack card! Huge combo with Paper Cut Flurry (hits 3 times = +3X dmg!)."))
			_body_box.add_child(_row("CLARITY / DRD", ScrapbookStyle.TEAL, "Your sanity! Dread (DRD) lowers Clarity. If Clarity hits 0, you become FRAYED and take +30% MORE damage until you recover Clarity!"))
			_body_box.add_child(_row("BLEED & EXP", ScrapbookStyle.CRIMSON, "BLEED deals HP damage at turn end, then drops by 1. EXPOSED makes a target take +50% MORE attack damage!"))
		2:
			_title_lbl.text = "FIELD GUIDE · 3. THE LAW OF TEARING"
			_body_box.add_child(_row("TEARS ON USE", Color("5C3A2E"), "Most Sigils tear into the SHREDDED pile when cast. They are GONE for the rest of this battle (unless mended with Thread & Needle)."))
			_body_box.add_child(_row("STAGE ASH", ScrapbookStyle.CRIMSON, "Gold-sealed Elder Rituals (Sever the Page, Author's Oath) burn to STAGE ASH — gone for the REST OF THE STAGE until stitched at a Sanctuary!"))
			_body_box.add_child(_row("KEEP / REUSE", ScrapbookStyle.TEAL, "Scrap Scratch (3 dmg) never tears — your safe fallback so you can never run completely out of cards."))
			_body_box.add_child(_row("SURVIVAL TIP", ScrapbookStyle.GOLD, "Don't spam Attacks blindly! Enemies across Stages I–III stack Bleed, Ward, and Dread. Rotate Defense & Support to survive!"))
