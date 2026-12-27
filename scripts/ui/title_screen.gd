class_name TitleScreen
extends Control
## Eldritch scrapbook grimoire cover screen.

signal play_pressed
signal codex_pressed

var _haptics_btn: Button
var _sfx_btn: Button
var _cutout: TextureRect
var _time: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()


func _build_ui() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.texture = load("res://assets/art/bg_title.jpg")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)

	# Ambient floating golden paper-dust particles (CPUParticles2D!)
	var dust := CPUParticles2D.new()
	dust.position = Vector2(640, 360)
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.emission_rect_extents = Vector2(620, 340)
	dust.amount = 28
	dust.lifetime = 4.2
	dust.gravity = Vector2(0, -14)
	dust.initial_velocity_min = 6.0
	dust.initial_velocity_max = 18.0
	dust.scale_amount_min = 2.0
	dust.scale_amount_max = 4.5
	dust.color = Color(0.89, 0.78, 0.50, 0.45)
	add_child(dust)

	# Wanderer cutout standing pinned on right spread
	_cutout = TextureRect.new()
	_cutout.texture = load("res://assets/art/player_cutout.png")
	_cutout.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cutout.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cutout.anchor_left = 0.62
	_cutout.anchor_top = 0.14
	_cutout.anchor_right = 0.90
	_cutout.anchor_bottom = 0.88
	add_child(_cutout)

	# Left dark-folio title plaque
	var left := VBoxContainer.new()
	left.anchor_left = 0.07
	left.anchor_top = 0.14
	left.anchor_right = 0.54
	left.anchor_bottom = 0.88
	left.add_theme_constant_override("separation", 18)
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(left)

	var tag := PanelContainer.new()
	tag.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tag.add_theme_stylebox_override("panel", ScrapbookStyle.make_paper_box(ScrapbookStyle.CRIMSON, ScrapbookStyle.INK, 2, 4, 12, 4, true))
	tag.add_child(ScrapbookStyle.make_label("STAGE I  ·  ELDRITCH SCRAPBOOK CARD BATTLER", 12, ScrapbookStyle.CREAM))
	left.add_child(tag)

	var title := ScrapbookStyle.make_label("TORN SIGILS", 58, ScrapbookStyle.CREAM, true)
	left.add_child(title)

	var sub := ScrapbookStyle.make_label(
		"Trapped inside The Fold, blades turn to ash.\nOnly stolen Sigil Cards can wound elder things—\nand every card you cast tears away.",
		17,
		ScrapbookStyle.PARCHMENT,
		true
	)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.add_child(sub)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 14)
	left.add_child(btn_row)

	var play_btn := Button.new()
	play_btn.text = "OPEN THE FOLIO"
	play_btn.custom_minimum_size = Vector2(230, 56)
	play_btn.add_theme_font_size_override("font_size", 20)
	ScrapbookStyle.style_button(play_btn, ScrapbookStyle.CRIMSON, ScrapbookStyle.CRIMSON_BRIGHT, ScrapbookStyle.CREAM, ScrapbookStyle.GOLD_BRIGHT, 8, 22, 12)
	play_btn.pressed.connect(func() -> void:
		AudioManager.play("paper_tear", -5.0)
		Juice.vibrate(32)
		play_pressed.emit()
	)
	btn_row.add_child(play_btn)

	var codex_btn := Button.new()
	codex_btn.text = "LORE CODEX"
	codex_btn.custom_minimum_size = Vector2(160, 56)
	codex_btn.add_theme_font_size_override("font_size", 17)
	ScrapbookStyle.style_button(codex_btn, ScrapbookStyle.PARCHMENT, ScrapbookStyle.CREAM, ScrapbookStyle.INK, ScrapbookStyle.INK, 8, 18, 12)
	codex_btn.pressed.connect(func() -> void:
		AudioManager.play("page_turn", -5.0)
		Juice.vibrate(18)
		codex_pressed.emit()
	)
	btn_row.add_child(codex_btn)

	# Toggles row
	var opt_row := HBoxContainer.new()
	opt_row.add_theme_constant_override("separation", 10)
	left.add_child(opt_row)

	_haptics_btn = Button.new()
	_haptics_btn.custom_minimum_size = Vector2(142, 38)
	_haptics_btn.pressed.connect(func() -> void:
		SaveManager.set_haptics(not SaveManager.haptics_enabled())
		_refresh_toggles()
		Juice.vibrate(25)
	)
	opt_row.add_child(_haptics_btn)

	_sfx_btn = Button.new()
	_sfx_btn.custom_minimum_size = Vector2(126, 38)
	_sfx_btn.pressed.connect(func() -> void:
		SaveManager.set_sfx(not SaveManager.sfx_enabled())
		_refresh_toggles()
		AudioManager.play("card_tap", -6.0)
	)
	opt_row.add_child(_sfx_btn)
	_refresh_toggles()

	var wins: int = int(SaveManager.data.get("best_wins", 0))
	if wins > 0:
		left.add_child(ScrapbookStyle.make_label("Stage I Cleared: %d×" % wins, 13, ScrapbookStyle.GOLD_BRIGHT, true))


func _refresh_toggles() -> void:
	var h_on: bool = SaveManager.haptics_enabled()
	_haptics_btn.text = "HAPTICS: ON" if h_on else "HAPTICS: OFF"
	ScrapbookStyle.style_button(_haptics_btn, ScrapbookStyle.TEAL if h_on else ScrapbookStyle.PARCHMENT_DARK, ScrapbookStyle.TEAL_BRIGHT if h_on else ScrapbookStyle.PARCHMENT, ScrapbookStyle.CREAM if h_on else ScrapbookStyle.INK, ScrapbookStyle.INK, 6, 12, 6)

	var s_on: bool = SaveManager.sfx_enabled()
	_sfx_btn.text = "SFX: ON" if s_on else "SFX: OFF"
	ScrapbookStyle.style_button(_sfx_btn, ScrapbookStyle.BRASS if s_on else ScrapbookStyle.PARCHMENT_DARK, ScrapbookStyle.BRASS_BRIGHT if s_on else ScrapbookStyle.PARCHMENT, ScrapbookStyle.CREAM if s_on else ScrapbookStyle.INK, ScrapbookStyle.INK, 6, 12, 6)


func _process(delta: float) -> void:
	_time += delta * 1.4
	if is_instance_valid(_cutout):
		_cutout.pivot_offset = _cutout.size * 0.5
		_cutout.rotation_degrees = sin(_time) * 1.6
