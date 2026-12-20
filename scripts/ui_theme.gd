class_name GameUiTheme
extends RefCounted

const NAVY := Color("173047")
const BLUE := Color("237fc7")
const BLUE_DARK := Color("17619c")
const ICE := Color("eaf8ff")
const GOLD := Color("ffc83d")
const SURFACE := Color(0.96, 0.99, 1.0, 0.94)


static func panel_style(color: Color = SURFACE, radius: int = 22) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.corner_radius_top_left = radius
    style.corner_radius_top_right = radius
    style.corner_radius_bottom_left = radius
    style.corner_radius_bottom_right = radius
    style.shadow_color = Color(0.03, 0.15, 0.25, 0.24)
    style.shadow_size = 10
    style.content_margin_left = 24
    style.content_margin_right = 24
    style.content_margin_top = 18
    style.content_margin_bottom = 18
    return style


static func apply_button(button: Button, primary: bool = true) -> void:
    button.custom_minimum_size = Vector2(340, 60)
    button.add_theme_font_size_override("font_size", 23)
    button.add_theme_color_override("font_color", Color.WHITE if primary else NAVY)
    button.add_theme_color_override("font_hover_color", Color.WHITE if primary else NAVY)
    button.add_theme_color_override("font_pressed_color", Color.WHITE)
    var normal_color := BLUE if primary else Color("dceff9")
    var hover_color := Color("3395dc") if primary else Color("c8e5f4")
    var pressed_color := BLUE_DARK if primary else BLUE
    button.add_theme_stylebox_override("normal", panel_style(normal_color, 16))
    button.add_theme_stylebox_override("hover", panel_style(hover_color, 16))
    button.add_theme_stylebox_override("pressed", panel_style(pressed_color, 16))
    var focus := panel_style(normal_color, 16)
    focus.border_width_left = 3
    focus.border_width_top = 3
    focus.border_width_right = 3
    focus.border_width_bottom = 3
    focus.border_color = GOLD
    button.add_theme_stylebox_override("focus", focus)


static func add_title_style(label: Label, size: int = 40) -> void:
    label.add_theme_font_size_override("font_size", size)
    label.add_theme_color_override("font_color", NAVY)
    label.add_theme_color_override("font_shadow_color", Color(1, 1, 1, 0.55))
    label.add_theme_constant_override("shadow_offset_x", 0)
    label.add_theme_constant_override("shadow_offset_y", 2)
