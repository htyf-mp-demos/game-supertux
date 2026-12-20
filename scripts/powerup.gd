class_name TuxPowerup
extends Area2D

signal collected(kind: String)

var kind := "grow"
var _base_y := 0.0
var _time := 0.0


func _ready() -> void:
    collision_layer = 0
    collision_mask = 1
    _base_y = position.y
    var sprite := Sprite2D.new()
    var texture_path := "res://assets/sprites/powerups/egg.png"
    if kind == "fire":
        texture_path = "res://assets/sprites/powerups/fire_flower.png"
    elif kind == "ice":
        texture_path = "res://assets/sprites/powerups/ice_flower.png"
    sprite.texture = load(texture_path)
    add_child(sprite)
    var collision := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 19.0
    collision.shape = shape
    add_child(collision)
    body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
    _time += delta
    position.y = _base_y + sin(_time * 3.0) * 5.0


func _on_body_entered(body: Node) -> void:
    if !body.has_method("grant_power"):
        return
    body.grant_power(kind)
    collected.emit(kind)
    queue_free()
