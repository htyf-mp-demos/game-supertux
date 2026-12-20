class_name TuxIceball
extends CharacterBody2D

signal removed
signal hit_target
signal bounced

const SPEED := 560.0
const MAX_DISTANCE := 900.0
const GRAVITY := 1450.0

var direction := 1.0
var _travelled := 0.0
var _finished := false


func _ready() -> void:
    collision_layer = 4
    collision_mask = 3
    velocity = Vector2(direction * SPEED, 0.0)
    var sprite := Sprite2D.new()
    sprite.texture = load("res://assets/sprites/projectiles/ice_bullet.png")
    add_child(sprite)
    var collision := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 10.0
    collision.shape = shape
    add_child(collision)


func _physics_process(delta: float) -> void:
    if _finished:
        return
    velocity.y += GRAVITY * delta
    rotation += direction * delta * 4.0
    var motion := velocity * delta
    var collision := move_and_collide(motion)
    _travelled += absf(motion.x)
    if collision != null:
        var body := collision.get_collider()
        if body.has_method("freeze"):
            body.freeze()
            hit_target.emit()
            _remove()
            return
        velocity = TuxFireball.bounced_velocity(velocity, collision.get_normal(), true)
        direction = signf(velocity.x) if !is_zero_approx(velocity.x) else direction
        bounced.emit()
    if _travelled >= MAX_DISTANCE:
        _remove()


func _remove() -> void:
    if _finished:
        return
    _finished = true
    removed.emit()
    queue_free()
