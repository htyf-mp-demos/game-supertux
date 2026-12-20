class_name TuxController
extends CharacterBody2D

signal died
signal fire_requested(origin: Vector2, direction: float)
signal ice_requested(origin: Vector2, direction: float)
signal power_changed(power_name: String)
signal jumped
signal hurt_received

enum PowerState { SMALL, BIG, FIRE, ICE }

## Values mirror the source Player constants; units are Godot pixels/second.
const WALK_ACCELERATION := 300.0
const RUN_ACCELERATION := 400.0
const MAX_WALK_SPEED := 230.0
const MAX_RUN_SPEED := 320.0
const WALK_SPEED := 100.0
const GRAVITY := 1450.0
const JUMP_SPEED := 520.0
const COYOTE_TIME := 0.1
const JUMP_BUFFER_TIME := 0.25

var _coyote_remaining := 0.0
var _jump_buffer_remaining := 0.0
var _walk_texture: Texture2D
var _jump_texture: Texture2D
var _big_walk_texture: Texture2D
var _big_jump_texture: Texture2D
var _sprite: Sprite2D
var _collision: CollisionShape2D
var _dying := false
var _power_state := PowerState.SMALL
var _invulnerable_remaining := 0.0
var _facing := 1.0
var death_y := 900.0


func _ready() -> void:
    add_to_group("player")
    _walk_texture = load("res://assets/sprites/player/tux_walk_0.png")
    _jump_texture = load("res://assets/sprites/player/tux_jump_0.png")
    _big_walk_texture = load("res://assets/sprites/player/tux_big_walk_0.png")
    _big_jump_texture = load("res://assets/sprites/player/tux_big_jump_0.png")
    _sprite = Sprite2D.new()
    _sprite.texture = _walk_texture
    _sprite.position = Vector2(0, -30)
    add_child(_sprite)
    _collision = CollisionShape2D.new()
    var shape := CapsuleShape2D.new()
    shape.radius = 15.5
    shape.height = 60.0
    _collision.shape = shape
    _collision.position = Vector2(0, -30)
    add_child(_collision)
    floor_snap_length = 8.0
    _update_appearance()


func _physics_process(delta: float) -> void:
    if _dying:
        return
    _invulnerable_remaining = maxf(_invulnerable_remaining - delta, 0.0)
    if _invulnerable_remaining > 0.0:
        _sprite.modulate.a = 0.35 if int(_invulnerable_remaining * 14.0) % 2 == 0 else 1.0
    else:
        _sprite.modulate.a = 1.0
    if is_on_floor():
        _coyote_remaining = COYOTE_TIME
    else:
        _coyote_remaining = maxf(_coyote_remaining - delta, 0.0)
        velocity.y += GRAVITY * delta
    if Input.is_action_just_pressed("jump"):
        _jump_buffer_remaining = JUMP_BUFFER_TIME
    else:
        _jump_buffer_remaining = maxf(_jump_buffer_remaining - delta, 0.0)
    if _jump_buffer_remaining > 0.0 and _coyote_remaining > 0.0:
        velocity.y = -JUMP_SPEED
        _jump_buffer_remaining = 0.0
        _coyote_remaining = 0.0
        jumped.emit()
    if Input.is_action_just_released("jump") and velocity.y < 0.0:
        velocity.y *= 0.48
    var direction := Input.get_axis("move_left", "move_right")
    if !is_zero_approx(direction):
        _facing = signf(direction)
    if _power_state == PowerState.FIRE and Input.is_action_just_pressed("action"):
        fire_requested.emit(global_position + Vector2(_facing * 30.0, -42.0), _facing)
    elif _power_state == PowerState.ICE and Input.is_action_just_pressed("action"):
        ice_requested.emit(global_position + Vector2(_facing * 30.0, -42.0), _facing)
    var running := Input.is_action_pressed("action")
    var acceleration := RUN_ACCELERATION if running else WALK_ACCELERATION
    var max_speed := MAX_RUN_SPEED if running else MAX_WALK_SPEED
    if !is_zero_approx(direction):
        if is_zero_approx(velocity.x):
            velocity.x = direction * WALK_SPEED
        velocity.x = move_toward(velocity.x, direction * max_speed, acceleration * delta)
        _sprite.flip_h = direction < 0.0
    else:
        velocity.x = move_toward(velocity.x, 0.0, WALK_ACCELERATION * 1.5 * delta)
    move_and_slide()
    var is_large := _power_state != PowerState.SMALL
    _sprite.texture = _big_jump_texture if is_large and !is_on_floor() else (_big_walk_texture if is_large else (_jump_texture if !is_on_floor() else _walk_texture))
    if global_position.y > death_y:
        die()


func die() -> void:
    if _dying:
        return
    _dying = true
    velocity = Vector2.ZERO
    modulate = Color(1.0, 0.35, 0.35, 1.0)
    died.emit()


func hurt() -> void:
    if _dying or _invulnerable_remaining > 0.0:
        return
    if _power_state == PowerState.FIRE or _power_state == PowerState.ICE:
        _set_power(PowerState.BIG)
        _invulnerable_remaining = 1.35
        hurt_received.emit()
    elif _power_state == PowerState.BIG:
        _set_power(PowerState.SMALL)
        _invulnerable_remaining = 1.35
        hurt_received.emit()
    else:
        die()


func respawn(at_position: Vector2) -> void:
    global_position = at_position
    velocity = Vector2.ZERO
    modulate = Color.WHITE
    _coyote_remaining = 0.0
    _jump_buffer_remaining = 0.0
    _dying = false
    _invulnerable_remaining = 0.0
    _set_power(PowerState.SMALL)


func bounce_from_stomp() -> void:
    velocity.y = -JUMP_SPEED * 0.62


func grant_power(kind: String) -> void:
    if kind == "fire":
        _set_power(PowerState.FIRE)
    elif kind == "ice":
        _set_power(PowerState.ICE)
    elif _power_state == PowerState.SMALL:
        _set_power(PowerState.BIG)


func can_break_bricks() -> bool:
    return _power_state != PowerState.SMALL


func get_power_name() -> String:
    match _power_state:
        PowerState.FIRE:
            return "fire"
        PowerState.ICE:
            return "ice"
        PowerState.BIG:
            return "big"
        _:
            return "small"


func _set_power(next_power: PowerState) -> void:
    if _power_state == next_power:
        return
    _power_state = next_power
    _update_appearance()
    power_changed.emit(get_power_name())


func _update_appearance() -> void:
    if _sprite == null or _collision == null:
        return
    var is_large := _power_state != PowerState.SMALL
    var shape := _collision.shape as CapsuleShape2D
    shape.height = 78.0 if is_large else 60.0
    shape.radius = 16.0 if is_large else 15.5
    _collision.position.y = -39.0 if is_large else -30.0
    _sprite.position.y = -40.0 if is_large else -30.0
    _sprite.texture = _big_jump_texture if is_large and !is_on_floor() else (_big_walk_texture if is_large else (_jump_texture if !is_on_floor() else _walk_texture))
    if _power_state == PowerState.FIRE:
        _sprite.modulate = Color("ffb18b")
    elif _power_state == PowerState.ICE:
        _sprite.modulate = Color("9ddcff")
    else:
        _sprite.modulate = Color.WHITE
