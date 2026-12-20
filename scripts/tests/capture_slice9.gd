extends SceneTree


func _init() -> void:
    call_deferred("_capture")


func _capture() -> void:
    var scene: PackedScene = load("res://scenes/main/main.tscn")
    var game := scene.instantiate()
    root.add_child(game)
    await process_frame
    game.call("_start_level")
    await process_frame
    var player: CharacterBody2D = game.get("_player")
    player.global_position = Vector2(3350, 412)
    player.velocity = Vector2.ZERO
    var camera := player.get_node_or_null("Camera2D") as Camera2D
    if camera != null:
        camera.reset_smoothing()
    await process_frame
    await process_frame
    var image := root.get_texture().get_image()
    if image == null:
        push_error("Active renderer does not expose a frame buffer")
        quit(1)
        return
    var result := image.save_png("/tmp/supertux-slice9-v0.8.2.png")
    if result != OK:
        push_error("Could not save slice 9 capture: %s" % error_string(result))
        quit(1)
        return
    print("SLICE9_CAPTURE: /tmp/supertux-slice9-v0.8.2.png")
    quit()
