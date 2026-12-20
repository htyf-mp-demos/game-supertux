class_name StalactiteHazard
extends CharacterBody2D

const GRAVITY := 1700.0
var _falling := false


func _ready() -> void:
    collision_layer = 2
    collision_mask = 1
    var sprite := Sprite2D.new()
    sprite.texture = load("res://assets/sprites/enemies/source/stalactite/stalactite_ice.png")
    sprite.position = Vector2(0, 22)
    add_child(sprite)
    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(28, 52)
    collision.shape = shape
    collision.position = Vector2(0, 22)
    add_child(collision)
    var trigger := Area2D.new()
    trigger.collision_layer = 0
    trigger.collision_mask = 1
    var trigger_collision := CollisionShape2D.new()
    var trigger_shape := RectangleShape2D.new()
    trigger_shape.size = Vector2(96, 420)
    trigger_collision.shape = trigger_shape
    trigger_collision.position = Vector2(0, 230)
    trigger.add_child(trigger_collision)
    trigger.body_entered.connect(func(body: Node):
        if body.has_method("hurt"):
            _falling = true
            trigger.queue_free()
    )
    add_child(trigger)


func _physics_process(delta: float) -> void:
    if !_falling:
        return
    velocity.y += GRAVITY * delta
    var collision := move_and_collide(velocity * delta)
    if collision == null:
        return
    var body := collision.get_collider()
    if body.has_method("hurt"):
        body.hurt()
    queue_free()
