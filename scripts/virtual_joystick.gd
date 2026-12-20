class_name PlatformerTouchStick
extends VirtualJoystick

## Godot 4.7 native following joystick, tuned for horizontal platforming.
## The native control owns one touch while other fingers remain available for
## jump/action buttons. Following mode keeps long drags comfortable.
const MAX_RADIUS := 66.0
const DEADZONE := 0.10


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    mouse_filter = Control.MOUSE_FILTER_STOP
    joystick_mode = VirtualJoystick.JOYSTICK_FOLLOWING
    joystick_size = MAX_RADIUS * 2.0
    tip_size = 72.0
    deadzone_ratio = DEADZONE
    clampzone_ratio = 0.70
    initial_offset_ratio = Vector2(0.38, 0.62)
    action_left = &"move_left"
    action_right = &"move_right"
    # Horizontal movement only: vertical drift is routed to inert actions so
    # the native control never competes with jump.
    for inert_action in [&"touch_stick_up", &"touch_stick_down"]:
        if !InputMap.has_action(inert_action):
            InputMap.add_action(inert_action)
    action_up = &"touch_stick_up"
    action_down = &"touch_stick_down"
    visibility_mode = VirtualJoystick.VISIBILITY_ALWAYS
    _apply_styles()
    _add_hint()


func release() -> void:
    Input.action_release("move_left")
    Input.action_release("move_right")
    Input.action_release("touch_stick_up")
    Input.action_release("touch_stick_down")


static func normalized_axis(offset_x: float, max_radius: float = MAX_RADIUS, deadzone: float = DEADZONE) -> float:
    if max_radius <= 0.0:
        return 0.0
    deadzone = clampf(deadzone, 0.0, 0.99)
    var raw := clampf(offset_x / max_radius, -1.0, 1.0)
    var magnitude := absf(raw)
    if magnitude <= deadzone:
        return 0.0
    return signf(raw) * ((magnitude - deadzone) / (1.0 - deadzone))


func _apply_styles() -> void:
    add_theme_stylebox_override("normal_joystick", _circle_style(Color(0.04, 0.16, 0.27, 0.28), Color(0.76, 0.94, 1.0, 0.76), 3))
    add_theme_stylebox_override("pressed_joystick", _circle_style(Color(0.04, 0.16, 0.27, 0.42), Color(1.0, 0.83, 0.35, 0.94), 4))
    add_theme_stylebox_override("normal_tip", _circle_style(Color(0.12, 0.42, 0.66, 0.92), Color(1, 1, 1, 0.84), 3))
    add_theme_stylebox_override("pressed_tip", _circle_style(Color("ffbd45"), Color(1, 1, 1, 0.96), 4))


func _circle_style(fill: Color, border: Color, border_width: int) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = fill
    style.border_color = border
    style.set_border_width_all(border_width)
    style.set_corner_radius_all(100)
    style.shadow_color = Color(0, 0, 0, 0.16)
    style.shadow_size = 5
    return style


func _add_hint() -> void:
    var hint := Label.new()
    hint.text = "移动  MOVE"
    hint.position = Vector2(16, 10)
    hint.add_theme_font_size_override("font_size", 17)
    hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.9))
    hint.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45))
    hint.add_theme_constant_override("shadow_offset_y", 2)
    hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(hint)


func _exit_tree() -> void:
    release()
