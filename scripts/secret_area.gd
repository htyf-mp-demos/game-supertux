class_name SecretArea
extends Area2D

signal discovered

const AREA_SIZE := Vector2(128, 160)

var area_size := AREA_SIZE
var _discovered := false
var _cover: Polygon2D


func _ready() -> void:
    collision_layer = 0
    collision_mask = 1
    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = area_size
    collision.shape = shape
    add_child(collision)
    _cover = Polygon2D.new()
    var half := area_size * 0.5
    _cover.polygon = PackedVector2Array([
        Vector2(-half.x, -half.y), Vector2(half.x, -half.y),
        Vector2(half.x, half.y), Vector2(-half.x, half.y)
    ])
    _cover.color = Color(0.72, 0.94, 1.0, 0.34)
    add_child(_cover)
    var icon := Sprite2D.new()
    icon.texture = load("res://assets/ui/hud/secret.png")
    icon.scale = Vector2(0.9, 0.9)
    icon.modulate = Color(1, 1, 1, 0.76)
    _cover.add_child(icon)
    body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
    if _discovered or !body.has_method("get_power_name"):
        return
    _discovered = true
    discovered.emit()
    collision_mask = 0
    if _cover == null:
        return
    var tween := create_tween().set_parallel(true)
    tween.tween_property(_cover, "modulate:a", 0.0, 1.0)
    tween.tween_property(_cover, "scale", Vector2(1.12, 1.12), 1.0)
    tween.chain().tween_callback(queue_free)


func is_discovered() -> bool:
    return _discovered
