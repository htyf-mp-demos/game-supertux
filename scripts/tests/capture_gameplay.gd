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
    await process_frame
    var image := root.get_texture().get_image()
    if image == null:
        push_error("Active renderer does not expose a frame buffer")
        quit(1)
        return
    var result := image.save_png("/tmp/supertux-joystick-v0.8.1.png")
    if result != OK:
        push_error("Could not save gameplay capture: %s" % error_string(result))
        quit(1)
        return
    print("GAMEPLAY_CAPTURE: /tmp/supertux-joystick-v0.8.1.png")
    quit()
