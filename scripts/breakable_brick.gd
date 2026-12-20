class_name BreakableBrick
extends StaticBody2D

const BrickFragmentScript = preload("res://scripts/brick_fragment.gd")

signal broken

var _breaking := false
var _sprite: Sprite2D


func _ready() -> void:
    collision_layer = 1
    collision_mask = 1
    _sprite = Sprite2D.new()
    _sprite.texture = load("res://assets/environment/props/brick.png")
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
    if _breaking or !body is CharacterBody2D:
        return
    if !is_head_hit(body.global_position.y, body.velocity.y, global_position.y):
        return
    if body.has_method("can_break_bricks") and body.can_break_bricks():
        _breaking = true
        broken.emit()
        _spawn_fragments()
        queue_free()
    else:
        var tween := create_tween()
        tween.tween_property(_sprite, "position:y", -6.0, 0.06)
        tween.tween_property(_sprite, "position:y", 0.0, 0.08)


static func is_head_hit(player_y: float, player_velocity_y: float, brick_y: float) -> bool:
    return player_velocity_y < -40.0 and player_y > brick_y + 14.0


func _spawn_fragments() -> void:
    var fragment_parent := get_parent()
    if fragment_parent == null or _sprite == null:
        return
    var velocities := [Vector2(-150, -330), Vector2(150, -330), Vector2(-115, -230), Vector2(115, -230)]
    for index in range(4):
        var fragment := BrickFragmentScript.new()
        var column := index % 2
        var row := index / 2
        fragment.global_position = global_position + Vector2(column * 16 - 8, row * 16 - 8)
        fragment_parent.add_child(fragment)
        fragment.launch(_sprite.texture, Rect2(column * 16, row * 16, 16, 16), velocities[index])


static func fragment_count() -> int:
    return 4
