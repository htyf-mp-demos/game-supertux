class_name TuxFireball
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
    sprite.texture = load("res://assets/sprites/projectiles/fire_bullet.png")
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
    rotation += direction * delta * 9.0
    var motion := velocity * delta
    var collision := move_and_collide(motion)
    _travelled += absf(motion.x)
    if collision != null:
        if _hit_body(collision.get_collider()):
            return
        var normal := collision.get_normal()
        if absf(normal.y) > 0.5:
            velocity = bounced_velocity(velocity, normal, false)
            bounced.emit()
        else:
            _remove()
            return
    if _travelled >= MAX_DISTANCE:
        _remove()


func _hit_body(body: Node) -> bool:
    if body.has_method("hit_by_fire"):
        body.hit_by_fire()
        hit_target.emit()
        _remove()
        return true
    if body.has_method("defeat_by_projectile"):
        body.defeat_by_projectile()
        hit_target.emit()
        _remove()
        return true
    return false


func _remove() -> void:
    if _finished:
        return
    _finished = true
    removed.emit()
    queue_free()


static func bounced_velocity(current: Vector2, normal: Vector2, is_ice: bool) -> Vector2:
    if absf(normal.y) > 0.5:
        if normal.y < 0.0:
            var bounce_y := clampf(-300.0 - absf(current.x) / 3.8, -500.0, -300.0)
            return Vector2(clampf(current.x, -450.0, 450.0), bounce_y)
        return Vector2(current.x, -current.y)
    if is_ice:
        return Vector2(-current.x, current.y)
    return Vector2.ZERO
