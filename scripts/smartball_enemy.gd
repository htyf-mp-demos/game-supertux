class_name SmartballEnemy
extends SnowballEnemy

## Source SmartBall uses the same speed as SnowBall but avoids drops over 16 px.
func _init() -> void:
    stay_on_ledges = true
    sprite_path = "res://assets/sprites/enemies/smartball_0.png"
