extends SceneTree


func _init() -> void:
    call_deferred("_run")


func _run() -> void:
    var scene: PackedScene = load("res://scenes/main/main.tscn")
    var game := scene.instantiate()
    root.add_child(game)
    await process_frame
    game.call("_start_level")
    await physics_frame
    var player: CharacterBody2D = game.get("_player")
    # Start shortly before the original secret at (8544, 544); this isolates
    # the route geometry while still using normal movement and jumping.
    player.global_position = Vector2(8200, 610)
    player.velocity = Vector2.ZERO
    Input.action_press("move_right")
    var jump_hold := 0
    for _frame in range(480):
        if jump_hold > 0:
            jump_hold -= 1
            if jump_hold == 0:
                Input.action_release("jump")
        elif player.is_on_floor() and player.global_position.x < 8720.0:
            Input.action_press("jump")
            jump_hold = 30
        await physics_frame
        if int(game.get("_secrets_found")) == 1:
            Input.action_release("move_right")
            Input.action_release("jump")
            print("SECRET_REACHABILITY: discovered at x=%.1f y=%.1f" % [player.global_position.x, player.global_position.y])
            quit()
            return
    Input.action_release("move_right")
    Input.action_release("jump")
    push_error("Secret route was not reachable with normal player movement")
    quit(1)
