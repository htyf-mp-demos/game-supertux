class_name SpikyEnemy
extends CharacterBody2D

signal defeated

const WALK_SPEED := 72.0
const GRAVITY := 1450.0

var sleeping := false
var _direction := -1.0
var _awake := true
var _sprite: Sprite2D


func _ready() -> void:
    collision_layer = 2
    collision_mask = 1
    _awake = !sleeping
    _sprite = Sprite2D.new()
    _sprite.texture = load("res://assets/sprites/enemies/source/spiky/spiky_sleep-0.png" if sleeping else "res://assets/sprites/enemies/source/spiky/spiky-0.png")
    _sprite.position = Vector2(0, -20)
    add_child(_sprite)
    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(32, 38)
    collision.shape = shape
    collision.position = Vector2(0, -19)
    add_child(collision)
    var damage := Area2D.new()
    damage.collision_layer = 0
    damage.collision_mask = 1
    var damage_collision := CollisionShape2D.new()
    damage_collision.shape = shape
    damage_collision.position = Vector2(0, -19)
    damage.add_child(damage_collision)
    damage.body_entered.connect(_on_body_entered)
    add_child(damage)


func _physics_process(delta: float) -> void:
    if !_awake:
        var player := get_tree().get_first_node_in_group("player")
        if player != null and global_position.distance_to(player.global_position) < 180.0:
            _awake = true
            _sprite.texture = load("res://assets/sprites/enemies/source/spiky/spiky-0.png")
        else:
            return
    if !is_on_floor():
        velocity.y += GRAVITY * delta
    velocity.x = _direction * WALK_SPEED
    move_and_slide()
    if is_on_wall():
        _direction *= -1.0
    _sprite.flip_h = _direction > 0.0


func _on_body_entered(body: Node) -> void:
    if body.has_method("hurt"):
        body.hurt()


func hit_by_fire() -> void:
    defeated.emit()
    queue_free()


func defeat_by_projectile() -> void:
    hit_by_fire()
