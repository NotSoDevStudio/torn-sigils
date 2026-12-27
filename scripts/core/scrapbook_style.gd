class_name ScrapbookStyle
extends RefCounted
## Warm sepia, torn newsprint, wax seal, and ink-black styling helpers.

const INK: Color = Color("1E1712")
const INK_SOFT: Color = Color("3E3024")
const SEPIA_DARK: Color = Color("2A2018")
const CREAM: Color = Color("F3E9D2")
const PARCHMENT: Color = Color("E5D5B5")
const PARCHMENT_DARK: Color = Color("CDB78F")
const TAPE: Color = Color(0.91, 0.85, 0.67, 0.72)

const CRIMSON: Color = Color("8C2D2E")     # Attack
const CRIMSON_BRIGHT: Color = Color("B8423F")
const BRASS: Color = Color("8E7037")       # Defense
const BRASS_BRIGHT: Color = Color("C19D52")
const TEAL: Color = Color("266E70")        # Support
const TEAL_BRIGHT: Color = Color("3B9A9B")
const GOLD: Color = Color("B88B2E")        # Ritual / Elder
const GOLD_BRIGHT: Color = Color("DFB654")
const DREAD: Color = Color("4A315B")       # Sanity / Dread


static func category_color(category: String) -> Color:
	match category:
		"ATTACK":
			return CRIMSON
		"DEFENSE":
			return BRASS
		"SUPPORT":
			return TEAL
		"RITUAL":
			return GOLD
		_:
			return INK_SOFT


static func category_label(category: String) -> String:
	match category:
		"ATTACK":
			return "ATTACK"
		"DEFENSE":
			return "DEFENSE"
		"SUPPORT":
			return "SUPPORT"
		"RITUAL":
			return "RITUAL"
		_:
			return "SIGIL"


static func make_paper_box(
	bg: Color = CREAM,
	border: Color = INK,
	border_w: int = 2,
	radius: int = 5,
	pad_h: int = 12,
	pad_v: int = 8,
	shadow: bool = true
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	if shadow:
		sb.shadow_color = Color(0.08, 0.05, 0.03, 0.42)
		sb.shadow_size = 6
		sb.shadow_offset = Vector2(3, 4)
	return sb


static func make_seal_box(color: Color, radius: int = 18, pad_h: int = 14, pad_v: int = 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.border_color = INK
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	sb.shadow_color = Color(0.07, 0.04, 0.02, 0.50)
	sb.shadow_size = 5
	sb.shadow_offset = Vector2(2, 3)
	return sb


static func style_button(
	btn: Button,
	bg: Color = PARCHMENT,
	hover: Color = CREAM,
	text_color: Color = INK,
	border_color: Color = INK,
	radius: int = 6,
	pad_h: int = 16,
	pad_v: int = 9
) -> void:
	btn.add_theme_stylebox_override("normal", make_paper_box(bg, border_color, 2, radius, pad_h, pad_v, true))
	btn.add_theme_stylebox_override("hover", make_paper_box(hover, border_color, 2, radius, pad_h, pad_v, true))
	btn.add_theme_stylebox_override("pressed", make_paper_box(bg.darkened(0.12), border_color, 3, radius, pad_h, pad_v, false))
	btn.add_theme_stylebox_override("disabled", make_paper_box(PARCHMENT_DARK, INK_SOFT, 2, radius, pad_h, pad_v, false))
	btn.add_theme_stylebox_override("focus", make_paper_box(hover, GOLD, 2, radius, pad_h, pad_v, false))
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", text_color)
	btn.add_theme_color_override("font_pressed_color", text_color)
	btn.add_theme_color_override("font_focus_color", text_color)
	btn.add_theme_color_override("font_disabled_color", Color("5A4A3A"))
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


static func make_label(text: String, size: int = 16, color: Color = INK, bold_outline: bool = false) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	if bold_outline:
		lbl.add_theme_color_override("font_outline_color", INK)
		lbl.add_theme_constant_override("outline_size", 4)
	return lbl


static func make_tape(size: Vector2 = Vector2(54, 16), rot_deg: float = -12.0) -> ColorRect:
	var t := ColorRect.new()
	t.color = TAPE
	t.custom_minimum_size = size
	t.size = size
	t.pivot_offset = size * 0.5
	t.rotation_degrees = rot_deg
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t
