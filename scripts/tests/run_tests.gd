extends SceneTree

const CapsuleAvoidanceScript = preload("res://scripts/capsule_avoidance.gd")
const SnowballEnemyScript = preload("res://scripts/snowball_enemy.gd")
const BonusBlockScript = preload("res://scripts/bonus_block.gd")
const BreakableBrickScript = preload("res://scripts/breakable_brick.gd")
const FireballScript = preload("res://scripts/fireball.gd")
const IceballScript = preload("res://scripts/iceball.gd")
const TuxControllerScript = preload("res://scripts/player_controller.gd")
const GameAudioScript = preload("res://scripts/audio_manager.gd")
const VirtualJoystickScript = preload("res://scripts/virtual_joystick.gd")
const JumpyEnemyScript = preload("res://scripts/jumpy_enemy.gd")
const SecretAreaScript = preload("res://scripts/secret_area.gd")
var _failures := 0


func _init() -> void:
    _test_project_contract()
    _test_capsule_coordinates()
    _test_capsule_avoidance()
    _test_snowball_stomp_rule()
    _test_smartball_ledge_rule()
    _test_bonus_block_rule()
    _test_power_states()
    _test_projectile_and_brick_rules()
    _test_audio_volume_rule()
    _test_virtual_joystick_rule()
    _test_jumpy_and_secret_rules()
    if _failures == 0:
        print("HTYF migration tests passed")
    quit(_failures)


func _expect(condition: bool, message: String) -> void:
    if !condition:
        _failures += 1
        push_error(message)


func _test_project_contract() -> void:
    _expect(ProjectSettings.get_setting("application/config/features").has("4.7"), "Godot feature must be 4.7")
    _expect(ResourceLoader.exists("res://scenes/main/main.tscn"), "Main scene must resolve")
    _expect(ResourceLoader.exists("res://_HTYF_SDK/htyf_sdk.tscn"), "HTYF SDK scene must resolve")
    _expect(ProjectSettings.has_setting("autoload/HtyfSdk"), "HtyfSdk autoload must remain registered")


func _test_capsule_coordinates() -> void:
    for pixel_ratio in [1, 3]:
        var result := {"ready": true, "rect": {"left": 1100, "top": 12, "width": 160, "height": 48}, "pixelRatio": pixel_ratio}
        _expect(CapsuleAvoidanceScript.parse_rect(result) == Rect2(1100, 12, 160, 48), "Logical coordinates changed at %sx" % pixel_ratio)
    _expect(CapsuleAvoidanceScript.parse_rect({"ready": false}) == Rect2(), "Pending capsule must be ignored")
    _expect(CapsuleAvoidanceScript.parse_rect({"ready": true, "rect": {"left": 0, "top": 0, "width": -1, "height": 2}}) == Rect2(), "Invalid capsule must be ignored")


func _test_capsule_avoidance() -> void:
    var capsule := Rect2(1100, 12, 160, 48)
    _expect(CapsuleAvoidanceScript.avoid_to_left(Rect2(1190, 16, 56, 56), capsule, 10) == 1034.0, "Overlapping control must move left")
    _expect(CapsuleAvoidanceScript.avoid_to_left(Rect2(900, 16, 56, 56), capsule, 10) == 900.0, "Safe same-row control moved")
    _expect(CapsuleAvoidanceScript.avoid_to_left(Rect2(1190, 100, 56, 56), capsule, 10) == 1190.0, "Control below capsule moved")


func _test_snowball_stomp_rule() -> void:
    _expect(SnowballEnemyScript.WALK_SPEED == 80.0, "Snowball speed must match source")
    _expect(SnowballEnemyScript.is_stomp(500.0, 200.0, 540.0), "Descending player above enemy must stomp")
    _expect(!SnowballEnemyScript.is_stomp(530.0, 200.0, 540.0), "Side contact must not stomp")
    _expect(!SnowballEnemyScript.is_stomp(500.0, -20.0, 540.0), "Rising player must not stomp")
    var frozen_enemy := SnowballEnemyScript.new()
    root.add_child(frozen_enemy)
    frozen_enemy.freeze()
    _expect(frozen_enemy.is_frozen(), "Iceball must freeze a freezable enemy")
    _expect(SnowballEnemyScript.kick_direction(100.0, 200.0) == 1.0, "Player on the left must kick ice right")
    _expect(SnowballEnemyScript.kick_direction(300.0, 200.0) == -1.0, "Player on the right must kick ice left")
    frozen_enemy.kick_frozen(1.0)
    _expect(frozen_enemy.is_frozen_sliding(), "Touching frozen enemy must start its slide")
    frozen_enemy.hit_by_fire()
    _expect(!frozen_enemy.is_frozen(), "Fireball must thaw a frozen enemy")
    _expect(!frozen_enemy.is_frozen_sliding(), "Thawing must stop frozen sliding")
    frozen_enemy.free()


func _test_smartball_ledge_rule() -> void:
    _expect(SnowballEnemyScript.is_unsafe_drop(false, INF), "Smartball must turn when no ground is ahead")
    _expect(SnowballEnemyScript.is_unsafe_drop(true, 24.0), "Smartball must avoid drops over source threshold")
    _expect(!SnowballEnemyScript.is_unsafe_drop(true, 12.0), "Smartball must accept a small step")


func _test_bonus_block_rule() -> void:
    _expect(BonusBlockScript.is_hit_from_below(520.0, -200.0, 470.0), "Rising player below block must activate it")
    _expect(!BonusBlockScript.is_hit_from_below(520.0, 20.0, 470.0), "Falling player must not activate block")
    _expect(!BonusBlockScript.is_hit_from_below(460.0, -200.0, 470.0), "Player above block must not activate it")


func _test_power_states() -> void:
    var grow_player := TuxControllerScript.new()
    _expect(grow_player.get_power_name() == "small", "Player must start small")
    grow_player.grant_power("grow")
    _expect(grow_player.get_power_name() == "big", "Egg must grow small Tux")
    _expect(grow_player.can_break_bricks(), "Big Tux must break bricks")
    grow_player.hurt()
    _expect(grow_player.get_power_name() == "small", "Big Tux damage must downgrade to small")
    grow_player.free()
    var fire_player := TuxControllerScript.new()
    fire_player.grant_power("fire")
    _expect(fire_player.get_power_name() == "fire", "Fire flower must grant fire power")
    fire_player.hurt()
    _expect(fire_player.get_power_name() == "big", "Fire damage must downgrade to big")
    fire_player.free()
    var ice_player := TuxControllerScript.new()
    ice_player.grant_power("ice")
    _expect(ice_player.get_power_name() == "ice", "Ice flower must grant ice power")
    ice_player.hurt()
    _expect(ice_player.get_power_name() == "big", "Ice damage must downgrade to big")
    ice_player.free()


func _test_projectile_and_brick_rules() -> void:
    _expect(FireballScript.SPEED == 560.0, "Fireball speed changed unexpectedly")
    _expect(IceballScript.SPEED == FireballScript.SPEED, "Iceball and fireball speeds must match")
    var floor_bounce := FireballScript.bounced_velocity(Vector2(560, 200), Vector2.UP, false)
    _expect(floor_bounce.y <= -300.0 and floor_bounce.y >= -500.0, "Projectile floor bounce must match source range")
    _expect(floor_bounce.x == 450.0, "Fast projectile horizontal speed must clamp after bouncing")
    _expect(FireballScript.bounced_velocity(Vector2(400, 50), Vector2.LEFT, false) == Vector2.ZERO, "Fireball must stop at a side wall")
    _expect(FireballScript.bounced_velocity(Vector2(400, 50), Vector2.LEFT, true).x == -400.0, "Iceball must reverse at a side wall")
    _expect(SnowballEnemyScript.FREEZE_DURATION == 8.0, "Enemy freeze duration must match source")
    _expect(SnowballEnemyScript.FROZEN_SLIDE_SPEED == 420.0, "Frozen enemy slide speed changed unexpectedly")
    _expect(BreakableBrickScript.is_head_hit(520.0, -180.0, 470.0), "Upward head hit must register")
    _expect(!BreakableBrickScript.is_head_hit(520.0, 80.0, 470.0), "Downward contact must not register")
    _expect(BreakableBrickScript.fragment_count() == 4, "Broken brick must create four fragments")


func _test_audio_volume_rule() -> void:
    _expect(GameAudioScript.volume_to_db(0.0) == -80.0, "Muted audio must use an inaudible dB value")
    _expect(is_equal_approx(GameAudioScript.volume_to_db(1.0), 0.0), "Full audio volume must be 0 dB")
    _expect(GameAudioScript.volume_to_db(0.5) < 0.0, "Partial audio volume must attenuate sound")


func _test_virtual_joystick_rule() -> void:
    _expect(VirtualJoystickScript.normalized_axis(0.0) == 0.0, "Joystick center must be neutral")
    _expect(VirtualJoystickScript.normalized_axis(6.0) == 0.0, "Joystick deadzone must reject thumb jitter")
    _expect(is_equal_approx(VirtualJoystickScript.normalized_axis(66.0), 1.0), "Joystick full-right must reach full strength")
    _expect(is_equal_approx(VirtualJoystickScript.normalized_axis(-66.0), -1.0), "Joystick full-left must reach full strength")
    var half_strength: float = VirtualJoystickScript.normalized_axis(33.0)
    _expect(half_strength > 0.35 and half_strength < 0.5, "Joystick must preserve analog magnitude outside the deadzone")


func _test_jumpy_and_secret_rules() -> void:
    _expect(JumpyEnemyScript.JUMP_SPEED == 600.0, "Jumpy launch speed must match the source")
    _expect(JumpyEnemyScript.FREEZE_DURATION == 8.0, "Jumpy freeze duration must match other freezable enemies")
    _expect(SecretAreaScript.AREA_SIZE == Vector2(128, 160), "Secret area must retain the source trigger dimensions")
    var jumpy := JumpyEnemyScript.new()
    root.add_child(jumpy)
    jumpy.freeze()
    _expect(jumpy.is_frozen(), "Ice must freeze Jumpy")
    jumpy.hit_by_fire()
    _expect(!jumpy.is_frozen(), "Fire must thaw frozen Jumpy")
    jumpy.free()
    var player := TuxControllerScript.new()
    root.add_child(player)
    var secret := SecretAreaScript.new()
    root.add_child(secret)
    var discoveries := [0]
    secret.discovered.connect(func(): discoveries[0] += 1)
    secret._on_body_entered(player)
    secret._on_body_entered(player)
    _expect(discoveries[0] == 1, "Secret area must count only its first player entry")
    secret.free()
    player.free()
