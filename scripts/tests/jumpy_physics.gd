extends SceneTree

const JumpyEnemyScript = preload("res://scripts/jumpy_enemy.gd")


func _init() -> void:
    call_deferred("_run")


func _run() -> void:
    var floor := StaticBody2D.new()
    floor.position = Vector2(300, 400)
    var floor_collision := CollisionShape2D.new()
    var floor_shape := RectangleShape2D.new()
    floor_shape.size = Vector2(600, 40)
    floor_collision.shape = floor_shape
    floor.add_child(floor_collision)
    root.add_child(floor)
    var target := Node2D.new()
    target.position = Vector2(500, 340)
    root.add_child(target)
    var jumpy: JumpyEnemy = JumpyEnemyScript.new()
    jumpy.position = Vector2(300, 300)
    jumpy.target = target
    root.add_child(jumpy)
    var launched := false
    for _frame in range(180):
        await physics_frame
        if jumpy.velocity.y < -550.0:
            launched = true
            break
    if !launched:
        push_error("Jumpy did not relaunch from the floor at source speed")
        quit(1)
        return
    if jumpy.direction != 1.0:
        push_error("Jumpy did not face the player")
        quit(1)
        return
    print("JUMPY_PHYSICS: floor relaunch and player-facing behavior passed")
    quit()
