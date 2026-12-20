extends SceneTree

var _failures := 0


func _init() -> void:
    call_deferred("_run")


func _run() -> void:
    var scene: PackedScene = load("res://scenes/main/main.tscn")
    var game := scene.instantiate()
    root.add_child(game)
    await process_frame
    game.call("_start_level", "welcome")
    await process_frame
    _expect(is_equal_approx(float(game.get("_level_width")), 9920.0), "Level 1 must preserve its original 310-tile width")
    _expect(is_equal_approx(float(game.get("_level_height")), 960.0), "Level 1 must preserve its original 30-tile height")
    _expect(game.get("_player") != null, "Level 1 must spawn Tux")
    game.call("_clear_screen")
    game.get("_progress")["welcome_complete"] = true
    game.call("_start_level", "journey")
    await process_frame
    _expect(is_equal_approx(float(game.get("_level_width")), 12160.0), "Level 2 must preserve its original 380-tile width")
    _expect(is_equal_approx(float(game.get("_level_height")), 1120.0), "Level 2 must preserve its original 35-tile height")
    _expect(String(game.get("_active_level_id")) == "journey", "Unlocked level 2 must become active")
    _expect(game.get("_player") != null, "Level 2 must spawn Tux")
    game.queue_free()
    if _failures == 0:
        print("Two-level lifecycle regression passed")
    quit(_failures)


func _expect(condition: bool, message: String) -> void:
    if !condition:
        _failures += 1
        push_error(message)
