class_name SnowballEnemy
extends CharacterBody2D

## The source SnowBall walks at 80 units/second and is defeated by a stomp.
signal defeated
signal freeze_changed(frozen: bool)
signal ice_kicked
signal ice_shattered

const WALK_SPEED := 80.0
const GRAVITY := 1450.0
const FREEZE_DURATION := 8.0
const FROZEN_SLIDE_SPEED := 420.0

var direction := -1.0
var stay_on_ledges := false
var sprite_path := "res://assets/sprites/enemies/snowball_0.png"
var _active := true
var _sprite: Sprite2D
var _ledge_ray: RayCast2D
var _frozen := false
var _freeze_remaining := 0.0
var _ice_overlay: Sprite2D
var _frozen_sliding := false


func _ready() -> void:
    collision_layer = 2
    collision_mask = 1
    _sprite = Sprite2D.new()
    _sprite.texture = load(sprite_path)
    _sprite.position = Vector2(0, -20)
    add_child(_sprite)
    _ice_overlay = Sprite2D.new()
    _ice_overlay.texture = load("res://assets/sprites/enemies/ice_overlay.png")
    _ice_overlay.position = Vector2(0, -20)
    _ice_overlay.scale = Vector2(0.78, 0.78)
    _ice_overlay.modulate.a = 0.82
    _ice_overlay.hide()
    add_child(_ice_overlay)
    var collision := CollisionShape2D.new()
    var shape := CapsuleShape2D.new()
    shape.radius = 15.0
    shape.height = 40.0
    collision.shape = shape
    collision.position = Vector2(0, -20)
    add_child(collision)
    var contact := Area2D.new()
    contact.collision_layer = 0
    contact.collision_mask = 1
    var contact_collision := CollisionShape2D.new()
    var contact_shape := RectangleShape2D.new()
    contact_shape.size = Vector2(42, 42)
    contact_collision.shape = contact_shape
    contact_collision.position = Vector2(0, -20)
    contact.add_child(contact_collision)
    contact.body_entered.connect(_on_body_entered)
    add_child(contact)
    _ledge_ray = RayCast2D.new()
    _ledge_ray.collision_mask = 1
    _ledge_ray.exclude_parent = true
    add_child(_ledge_ray)
    _update_ledge_ray()


func _physics_process(delta: float) -> void:
    if !_active:
        return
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
            var collision := get_slide_collision(index)
            var collider := collision.get_collider()
            if collider != self and collider != null and collider.has_method("defeat_by_projectile"):
                collider.defeat_by_projectile()
                _shatter_frozen()
                return
            if collider is StaticBody2D and absf(collision.get_normal().x) > 0.5:
                _shatter_frozen()
                return
        return
    if !is_on_floor():
        velocity.y += GRAVITY * delta
    velocity.x = direction * WALK_SPEED
    move_and_slide()
    if is_on_wall():
        direction *= -1.0
    elif stay_on_ledges and is_on_floor():
        _update_ledge_ray()
        _ledge_ray.force_raycast_update()
        var drop_distance := absf(_ledge_ray.get_collision_point().y - global_position.y) if _ledge_ray.is_colliding() else INF
        if is_unsafe_drop(_ledge_ray.is_colliding(), drop_distance):
            direction *= -1.0
    _update_ledge_ray()
    _sprite.flip_h = direction > 0.0


func _update_ledge_ray() -> void:
    if _ledge_ray == null:
        return
    _ledge_ray.position = Vector2(direction * 24.0, -4.0)
    _ledge_ray.target_position = Vector2(0, 28.0)


func _on_body_entered(body: Node) -> void:
    if !_active or !body.has_method("hurt"):
        return
    if _frozen:
        kick_frozen(kick_direction(body.global_position.x, global_position.x))
        return
    if is_stomp(body.global_position.y, body.velocity.y, global_position.y):
        _active = false
        body.bounce_from_stomp()
        defeated.emit()
        var tween := create_tween()
        tween.tween_property(self, "scale", Vector2(1.25, 0.15), 0.12)
        tween.tween_callback(queue_free)
    elif !_frozen:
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
    collision_mask = 1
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


func kick_frozen(kick_direction_value: float) -> void:
    if !_active or !_frozen or _frozen_sliding:
        return
    direction = 1.0 if kick_direction_value >= 0.0 else -1.0
    _frozen_sliding = true
    collision_mask = 3
    velocity = Vector2(direction * FROZEN_SLIDE_SPEED, 0.0)
    ice_kicked.emit()


func is_frozen_sliding() -> bool:
    return _frozen_sliding


func _shatter_frozen() -> void:
    if !_active:
        return
    ice_shattered.emit()
    defeat_by_projectile()


static func is_stomp(player_y: float, player_velocity_y: float, enemy_y: float) -> bool:
    return player_velocity_y > 80.0 and player_y < enemy_y - 14.0


static func is_unsafe_drop(has_ground: bool, drop_distance: float) -> bool:
    return !has_ground or drop_distance > 16.0


static func kick_direction(player_x: float, enemy_x: float) -> float:
    return 1.0 if player_x < enemy_x else -1.0
