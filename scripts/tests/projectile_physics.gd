extends SceneTree

const FireballScript = preload("res://scripts/fireball.gd")
const IceballScript = preload("res://scripts/iceball.gd")
const BreakableBrickScript = preload("res://scripts/breakable_brick.gd")
const BrickFragmentScript = preload("res://scripts/brick_fragment.gd")


func _init() -> void:
    call_deferred("_run")


func _run() -> void:
    var floor_body := _add_block(Vector2(0, 100), Vector2(900, 20))
    var fireball := FireballScript.new()
    fireball.position = Vector2(-180, 45)
    var bounce_state := {"happened": false}
    fireball.bounced.connect(func(): bounce_state.happened = true)
    root.add_child(fireball)
    for _frame in range(45):
        await physics_frame
        if bounce_state.happened:
            break
    if !bounce_state.happened or !is_instance_valid(fireball) or fireball.velocity.y >= 0.0:
        push_error("PROJECTILE_PHYSICS: fireball did not bounce upward from floor")
        quit(1)
        return
    fireball.queue_free()
    floor_body.queue_free()
    await physics_frame

    _add_block(Vector2(120, -180), Vector2(20, 220))
    var wall_fireball := FireballScript.new()
    wall_fireball.position = Vector2(0, -180)
    root.add_child(wall_fireball)
    var wall_iceball := IceballScript.new()
    wall_iceball.position = Vector2(0, -120)
    root.add_child(wall_iceball)
    for _frame in range(30):
        await physics_frame
    if is_instance_valid(wall_fireball) and !wall_fireball.is_queued_for_deletion():
        push_error("PROJECTILE_PHYSICS: fireball did not disappear at side wall")
        quit(1)
        return
    if !is_instance_valid(wall_iceball) or wall_iceball.velocity.x >= 0.0:
        push_error("PROJECTILE_PHYSICS: iceball did not reverse at side wall")
        quit(1)
        return
    var brick := BreakableBrickScript.new()
    brick.position = Vector2(-200, -200)
    root.add_child(brick)
    await physics_frame
    brick.call("_spawn_fragments")
    var fragments := 0
    for child in root.get_children():
        if child.get_script() == BrickFragmentScript:
            fragments += 1
    if fragments != 4:
        push_error("PROJECTILE_PHYSICS: brick spawned %d fragments instead of 4" % fragments)
        quit(1)
        return
    print("PROJECTILE_PHYSICS: floor bounce, wall rules and brick fragments passed")
    quit(0)


func _add_block(center: Vector2, size: Vector2) -> StaticBody2D:
    var body := StaticBody2D.new()
    body.position = center
    var collision := CollisionShape2D.new()
    var rectangle := RectangleShape2D.new()
    rectangle.size = size
    collision.shape = rectangle
    body.add_child(collision)
    root.add_child(body)
    return body
