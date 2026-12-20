class_name BrickFragment
extends Sprite2D

const GRAVITY := 980.0
const LIFETIME := 1.0

var velocity := Vector2.ZERO
var _age := 0.0
var _spin := 0.0


func launch(source_texture: Texture2D, source_region: Rect2, launch_velocity: Vector2) -> void:
    texture = source_texture
    region_enabled = true
    region_rect = source_region
    velocity = launch_velocity
    _spin = signf(launch_velocity.x) * 7.0
    z_index = 4


func _physics_process(delta: float) -> void:
    _age += delta
    velocity.y += GRAVITY * delta
    position += velocity * delta
    rotation += _spin * delta
    if _age > 0.65:
        modulate.a = clampf(1.0 - (_age - 0.65) / 0.35, 0.0, 1.0)
    if _age >= LIFETIME:
        queue_free()
