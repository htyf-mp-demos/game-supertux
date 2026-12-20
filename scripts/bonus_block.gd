class_name BonusBlock
extends StaticBody2D

signal coin_released

var _used := false
var _sprite: Sprite2D


func _ready() -> void:
    collision_layer = 1
    collision_mask = 1
    _sprite = Sprite2D.new()
    _sprite.texture = load("res://assets/environment/props/bonus_block_full.png")
    add_child(_sprite)
    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(32, 32)
    collision.shape = shape
    add_child(collision)
    var underside := Area2D.new()
    underside.collision_layer = 0
    underside.collision_mask = 1
    var underside_collision := CollisionShape2D.new()
    var underside_shape := RectangleShape2D.new()
    underside_shape.size = Vector2(28, 12)
    underside_collision.shape = underside_shape
    underside_collision.position = Vector2(0, 18)
    underside.add_child(underside_collision)
    underside.body_entered.connect(_on_body_entered)
    add_child(underside)


func _on_body_entered(body: Node) -> void:
    if _used or !body is CharacterBody2D:
        return
    if is_hit_from_below(body.global_position.y, body.velocity.y, global_position.y):
        _used = true
        _sprite.texture = load("res://assets/environment/props/bonus_block_empty.png")
        coin_released.emit()
        var tween := create_tween()
        tween.tween_property(_sprite, "position:y", -8.0, 0.07)
        tween.tween_property(_sprite, "position:y", 0.0, 0.09)


static func is_hit_from_below(player_y: float, player_velocity_y: float, block_y: float) -> bool:
    return player_velocity_y < -40.0 and player_y > block_y + 14.0
