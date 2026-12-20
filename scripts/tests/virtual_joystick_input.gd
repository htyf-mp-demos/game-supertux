extends SceneTree

const VirtualJoystickScript = preload("res://scripts/virtual_joystick.gd")

var _failures := 0


func _init() -> void:
    call_deferred("_run")


func _run() -> void:
    root.size = Vector2i(1280, 720)
    for action in ["move_left", "move_right"]:
        if !InputMap.has_action(action):
            InputMap.add_action(action)
    var joystick: PlatformerTouchStick = VirtualJoystickScript.new()
    joystick.position = Vector2(12, 474)
    joystick.size = Vector2(310, 234)
    root.add_child(joystick)
    await process_frame

    var origin := Vector2(130, 608)
    Input.parse_input_event(_touch(3, true, origin))
    Input.parse_input_event(_drag(3, origin + Vector2(66, 0)))
    await process_frame
    _expect(Input.is_action_pressed("move_right"), "Owned touch drag must press move_right")
    _expect(!Input.is_action_pressed("move_left"), "Right drag must release move_left")
    _expect(Input.get_action_strength("move_right") > 0.99, "Full drag must preserve analog strength")

    Input.parse_input_event(_touch(7, true, origin - Vector2(30, 0)))
    Input.parse_input_event(_drag(7, origin - Vector2(90, 0)))
    await process_frame
    _expect(Input.is_action_pressed("move_right"), "A second finger must not steal joystick ownership")

    Input.parse_input_event(_drag(3, origin - Vector2(180, 0)))
    await process_frame
    _expect(Input.is_action_pressed("move_left"), "Owned touch must remain tracked outside the control")
    _expect(!Input.is_action_pressed("move_right"), "Direction reversal must release the old action")

    Input.parse_input_event(_touch(3, false, origin - Vector2(300, 0)))
    await process_frame
    _expect(!Input.is_action_pressed("move_left") and !Input.is_action_pressed("move_right"), "Touch release must clear movement")

    joystick.queue_free()
    if _failures == 0:
        print("Virtual joystick input regression passed")
    quit(_failures)


func _touch(index: int, pressed: bool, position: Vector2) -> InputEventScreenTouch:
    var event := InputEventScreenTouch.new()
    event.index = index
    event.pressed = pressed
    event.position = position
    return event


func _drag(index: int, position: Vector2) -> InputEventScreenDrag:
    var event := InputEventScreenDrag.new()
    event.index = index
    event.position = position
    return event


func _expect(condition: bool, message: String) -> void:
    if !condition:
        _failures += 1
        push_error(message)
