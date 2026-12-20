class_name JumpyEnemy
extends CharacterBody2D

## Source Jumpy is a stationary enemy that launches upward at 600 px/s each
## time it touches the ground. It faces the nearest player and is freezable.
signal defeated
signal freeze_changed(frozen: bool)
signal ice_kicked
signal ice_shattered

const JUMP_SPEED := 600.0
const GRAVITY := 1450.0
const FREEZE_DURATION := 8.0
const FROZEN_SLIDE_SPEED := 420.0

var target: Node2D
var direction := -1.0
var _active := true
var _frozen := false
var _frozen_sliding := false
var _freeze_remaining := 0.0
var _sprite: Sprite2D
var _up_texture: Texture2D
var _down_texture: Texture2D
var _ice_overlay: Sprite2D


func _ready() -> void:
    collision_layer = 2
    collision_mask = 1
    _up_texture = load("res://assets/sprites/enemies/jumpy/up.png")
    _down_texture = load("res://assets/sprites/enemies/jumpy/down.png")
    _sprite = Sprite2D.new()
    _sprite.texture = _down_texture
    _sprite.position = Vector2(0, -34)
    add_child(_sprite)
    _ice_overlay = Sprite2D.new()
    _ice_overlay.texture = load("res://assets/sprites/enemies/ice_overlay.png")
    _ice_overlay.position = Vector2(0, -34)
    _ice_overlay.scale = Vector2(0.9, 1.25)
    _ice_overlay.modulate.a = 0.78
    _ice_overlay.hide()
    add_child(_ice_overlay)
    var collision := CollisionShape2D.new()
    var shape := CapsuleShape2D.new()
    shape.radius = 18.0
    shape.height = 64.0
    collision.shape = shape
    collision.position = Vector2(0, -32)
    add_child(collision)
    var contact := Area2D.new()
    contact.collision_layer = 0
    contact.collision_mask = 1
    var contact_collision := CollisionShape2D.new()
    var contact_shape := RectangleShape2D.new()
    contact_shape.size = Vector2(48, 68)
    contact_collision.shape = contact_shape
    contact_collision.position = Vector2(0, -34)
    contact.add_child(contact_collision)
    contact.body_entered.connect(_on_body_entered)
    add_child(contact)


func _physics_process(delta: float) -> void:
    if !_active:
        return
    _update_facing()
    if _frozen:
        _freeze_remaining -= delta
        if _freeze_remaining <= 0.0:
            unfreeze()
            return
        if !_frozen_sliding:
            velocity = Vector2.ZERO
            return
        if !is_on_floor():
            velocity.y += GRAVITY * delta
        velocity.x = direction * FROZEN_SLIDE_SPEED
        move_and_slide()
        for index in get_slide_collision_count():
            var slide := get_slide_collision(index)
            var collider := slide.get_collider()
            if collider != self and collider != null and collider.has_method("defeat_by_projectile"):
                collider.defeat_by_projectile()
                _shatter_frozen()
                return
            if collider is StaticBody2D and absf(slide.get_normal().x) > 0.5:
                _shatter_frozen()
                return
        return
    if !is_on_floor():
        velocity.y += GRAVITY * delta
    else:
        velocity.y = -JUMP_SPEED
    velocity.x = 0.0
    move_and_slide()
    _sprite.texture = _up_texture if velocity.y < 0.0 else _down_texture


func _update_facing() -> void:
    if is_instance_valid(target):
        direction = 1.0 if target.global_position.x > global_position.x else -1.0
    if _sprite != null:
        _sprite.flip_h = direction > 0.0


func _on_body_entered(body: Node) -> void:
    if !_active or !body.has_method("hurt"):
        return
    if _frozen:
        kick_frozen(SnowballEnemy.kick_direction(body.global_position.x, global_position.x))
    elif SnowballEnemy.is_stomp(body.global_position.y, body.velocity.y, global_position.y):
        _active = false
        body.bounce_from_stomp()
        defeated.emit()
        var tween := create_tween().set_parallel(true)
        tween.tween_property(self, "scale", Vector2(1.25, 0.12), 0.12)
        tween.tween_property(self, "modulate:a", 0.0, 0.12)
        tween.chain().tween_callback(queue_free)
    else:
        body.hurt()


func defeat_by_projectile() -> void:
    if !_active:
        return
    _active = false
    defeated.emit()
    var tween := create_tween().set_parallel(true)
    tween.tween_property(self, "scale", Vector2(0.2, 0.2), 0.14)
    tween.tween_property(self, "modulate:a", 0.0, 0.14)
    tween.chain().tween_callback(queue_free)


func freeze() -> void:
    if !_active:
        return
    var was_frozen := _frozen
    _frozen = true
    _frozen_sliding = false
    _freeze_remaining = FREEZE_DURATION
    velocity = Vector2.ZERO
    if _sprite != null:
        _sprite.modulate = Color("99c9ed")
    if _ice_overlay != null:
        _ice_overlay.show()
    if !was_frozen:
        freeze_changed.emit(true)


func unfreeze() -> void:
    if !_frozen:
        return
    _frozen = false
    _frozen_sliding = false
    _freeze_remaining = 0.0
    collision_mask = 1
    if _sprite != null:
        _sprite.modulate = Color.WHITE
    if _ice_overlay != null:
        _ice_overlay.hide()
    freeze_changed.emit(false)


func hit_by_fire() -> void:
    if _frozen:
        unfreeze()
    else:
        defeat_by_projectile()


func is_frozen() -> bool:
    return _frozen


func is_frozen_sliding() -> bool:
    return _frozen_sliding


func kick_frozen(kick_direction_value: float) -> void:
    if !_active or !_frozen or _frozen_sliding:
        return
    direction = 1.0 if kick_direction_value >= 0.0 else -1.0
    _frozen_sliding = true
    collision_mask = 3
    velocity = Vector2(direction * FROZEN_SLIDE_SPEED, 0.0)
    ice_kicked.emit()


func _shatter_frozen() -> void:
    if !_active:
        return
    ice_shattered.emit()
    defeat_by_projectile()
