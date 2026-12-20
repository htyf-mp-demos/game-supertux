extends SceneTree

const TuxControllerScript = preload("res://scripts/player_controller.gd")
const LevelLayoutScript = preload("res://scripts/level_layout.gd")

var _jumped := false


func _init() -> void:
    call_deferred("_run")


func _run() -> void:
    for action in ["move_left", "move_right", "jump", "action"]:
        if !InputMap.has_action(action):
            InputMap.add_action(action)
    _add_block(Vector2(2100, 650), Vector2(4200, 140))
    _add_block(LevelLayoutScript.START_PLATFORM_CENTER, LevelLayoutScript.START_PLATFORM_SIZE)
    for bonus_position in LevelLayoutScript.START_BONUS_BLOCKS:
        _add_block(bonus_position, Vector2(32, 32))
    var player: CharacterBody2D = TuxControllerScript.new()
    player.position = Vector2(160, 580)
    root.add_child(player)
    await physics_frame
    player.jumped.connect(func(): _jumped = true)
    Input.action_press("move_right")
    var jump_started := false
    var jump_frames := 0
    for _frame in range(360):
        if !jump_started and player.global_position.x >= 500.0:
            Input.action_press("jump")
            jump_started = true
        if jump_started:
            jump_frames += 1
            if jump_frames == 28:
                Input.action_release("jump")
        await physics_frame
        if player.global_position.x >= 820.0:
            break
    Input.action_release("move_right")
    Input.action_release("jump")
    if !_jumped:
        push_error("START_TRAVERSAL: jump input was not accepted")
        quit(1)
        return
    if player.global_position.x < 820.0:
        push_error("START_TRAVERSAL: blocked at x=%.1f y=%.1f" % [player.global_position.x, player.global_position.y])
        quit(1)
        return
    print("START_TRAVERSAL: passed at x=%.1f y=%.1f" % [player.global_position.x, player.global_position.y])
    quit(0)


func _add_block(center: Vector2, size: Vector2) -> void:
    var body := StaticBody2D.new()
    body.position = center
    var collision := CollisionShape2D.new()
    var rectangle := RectangleShape2D.new()
    rectangle.size = size
    collision.shape = rectangle
    body.add_child(collision)
    root.add_child(body)
