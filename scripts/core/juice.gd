class_name Juice
extends RefCounted
## Game-feel toolkit: Android haptics, hitstop, screen shake, CPUParticles2D bursts, and floating numbers.
## Always uses CPUParticles2D (never GPUParticles2D) for full GL Compatibility Android support.


static func vibrate(duration_ms: int = 28, amplitude: float = -1.0) -> void:
	if not SaveManager.haptics_enabled():
		return
	if OS.has_feature("android") or OS.has_feature("ios"):
		Input.vibrate_handheld(duration_ms, amplitude)


static func hitstop(tree: SceneTree, duration: float = 0.045, slow_scale: float = 0.08) -> void:
	if DisplayServer.get_name() == "headless":
		return
	Engine.time_scale = slow_scale
	var timer := tree.create_timer(duration, true, false, true)
	timer.timeout.connect(func() -> void:
		Engine.time_scale = 1.0
	)


static func spawn_burst(
	parent: Node,
	pos: Vector2,
	color: Color,
	amount: int = 18,
	speed_min: float = 110.0,
	speed_max: float = 310.0,
	gravity_y: float = 520.0,
	scale_min: float = 4.0,
	scale_max: float = 10.0,
	lifetime: float = 0.65
) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 0.92
	p.amount = amount
	p.lifetime = lifetime
	p.spread = 180.0
	p.direction = Vector2(0, -1)
	p.gravity = Vector2(0, gravity_y)
	p.initial_velocity_min = speed_min
	p.initial_velocity_max = speed_max
	p.angular_velocity_min = -320.0
	p.angular_velocity_max = 320.0
	p.scale_amount_min = scale_min
	p.scale_amount_max = scale_max
	p.color = color
	p.z_index = 90
	parent.add_child(p)
	p.emitting = true
	var t := parent.get_tree().create_timer(lifetime + 0.25)
	t.timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free()
	)


static func spawn_paper_tear(parent: Node, pos: Vector2, accent: Color, is_stage: bool = false) -> void:
	spawn_burst(parent, pos, ScrapbookStyle.CREAM, 16 if not is_stage else 26, 90.0, 290.0, 420.0, 5.0, 12.0, 0.78)
	spawn_burst(parent, pos, accent, 12 if not is_stage else 22, 120.0, 340.0, 360.0, 4.0, 9.0, 0.70)
	if is_stage:
		spawn_burst(parent, pos, ScrapbookStyle.GOLD_BRIGHT, 16, 150.0, 380.0, 220.0, 3.0, 8.0, 0.85)


static func spawn_popup(
	parent: Node,
	pos: Vector2,
	text: String,
	color: Color = ScrapbookStyle.CRIMSON_BRIGHT,
	font_size: int = 28,
	rise: float = 68.0
) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.z_index = 100
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", ScrapbookStyle.INK)
	lbl.add_theme_constant_override("outline_size", 5)
	lbl.position = pos - Vector2(90, 24)
	lbl.custom_minimum_size = Vector2(180, 40)
	lbl.pivot_offset = Vector2(90, 20)
	lbl.scale = Vector2(1.35, 1.35)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(lbl)

	var tw := parent.create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "position:y", lbl.position.y - rise, 0.88).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.36).set_delay(0.55)
	tw.chain().tween_callback(func() -> void:
		if is_instance_valid(lbl):
			lbl.queue_free()
	)
