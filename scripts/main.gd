extends Node2D

## First vertical slice: title, Icy Island, a playable first level, touch input,
## persistence, lifecycle pause and local HTYF capsule avoidance.
const CapsuleAvoidanceScript = preload("res://scripts/capsule_avoidance.gd")
const TuxControllerScript = preload("res://scripts/player_controller.gd")
const SnowballEnemyScript = preload("res://scripts/snowball_enemy.gd")
const SmartballEnemyScript = preload("res://scripts/smartball_enemy.gd")
const JumpyEnemyScript = preload("res://scripts/jumpy_enemy.gd")
const SpikyEnemyScript = preload("res://scripts/spiky_enemy.gd")
const StalactiteHazardScript = preload("res://scripts/stalactite_hazard.gd")
const SecretAreaScript = preload("res://scripts/secret_area.gd")
const BonusBlockScript = preload("res://scripts/bonus_block.gd")
const PowerupScript = preload("res://scripts/powerup.gd")
const FireballScript = preload("res://scripts/fireball.gd")
const IceballScript = preload("res://scripts/iceball.gd")
const BreakableBrickScript = preload("res://scripts/breakable_brick.gd")
const GameAudioScript = preload("res://scripts/audio_manager.gd")
const LevelLayoutScript = preload("res://scripts/level_layout.gd")
const SourceLevelTerrainScript = preload("res://scripts/source_level_terrain.gd")
const VirtualJoystickScript = preload("res://scripts/virtual_joystick.gd")
const UiTheme = preload("res://scripts/ui_theme.gd")
const SAVE_PATH := "user://supertux_progress.json"
const LEVELS := {
    "welcome": {"title": "欢迎来到南极洲\nWelcome to Antarctica", "path": "res://assets/levels/welcome_antarctica.json", "complete_key": "welcome_complete"},
    "journey": {"title": "旅程开始\nThe Journey Begins", "path": "res://assets/levels/journey_begins.json", "complete_key": "journey_complete"}
}

var _screen_layer: CanvasLayer
var _hud_layer: CanvasLayer
var _audio: GameAudio
var _player: TuxController
var _pause_button: Button
var _pause_overlay: Control
var _status_label: Label
var _message_label: Label
var _power_label: Label
var _level_progress: ProgressBar
var _virtual_joystick: PlatformerTouchStick
var _capsule_unsubscribe: Callable
var _progress := {"welcome_complete": false, "journey_complete": false, "coins": 0, "best_coins": 0, "best_time": 0.0, "music_volume": 0.65, "sfx_volume": 0.8, "haptics": true}
var _active_level_id := "welcome"
var _level_width := 4200.0
var _level_height := 720.0
var _secret_total := 1
var _playing := false
var _spawn_position := Vector2(160, 580)
var _lives := 3
var _level_coins := 0
var _checkpoint_active := false
var _message_generation := 0
var _elapsed := 0.0
var _active_fireballs := 0
var _blocks_broken := 0
var _freeze_hits := 0
var _enemies_defeated := 0
var _projectile_hits := 0
var _secrets_found := 0


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _ensure_input_actions()
    _load_progress()
    _audio = GameAudioScript.new()
    add_child(_audio)
    _audio.set_music_volume(float(_progress.music_volume))
    _audio.set_sfx_volume(float(_progress.sfx_volume))
    HtyfSdk.set_host_lifecycle_callback(_on_host_lifecycle)
    _show_title()


func _process(delta: float) -> void:
    if _playing and !get_tree().paused:
        _elapsed += delta
        if _level_progress != null and _player != null:
            _level_progress.value = clampf(_player.global_position.x / _level_width, 0.0, 1.0)
        _update_status()


func _exit_tree() -> void:
    _release_capsule_watch()
    _release_touch_actions()
    HtyfSdk.set_host_lifecycle_callback()


func _ensure_input_actions() -> void:
    for action in ["move_left", "move_right", "jump", "action", "pause"]:
        if !InputMap.has_action(action):
            InputMap.add_action(action)
    _add_key("move_left", KEY_A)
    _add_key("move_left", KEY_LEFT)
    _add_key("move_right", KEY_D)
    _add_key("move_right", KEY_RIGHT)
    _add_key("jump", KEY_SPACE)
    _add_key("jump", KEY_UP)
    _add_key("action", KEY_SHIFT)
    _add_key("pause", KEY_ESCAPE)


func _add_key(action: StringName, keycode: Key) -> void:
    for existing in InputMap.action_get_events(action):
        if existing is InputEventKey and existing.physical_keycode == keycode:
            return
    var event := InputEventKey.new()
    event.physical_keycode = keycode
    InputMap.action_add_event(action, event)


func _unhandled_input(event: InputEvent) -> void:
    if _playing and event.is_action_pressed("pause"):
        _toggle_pause()


func _clear_screen() -> void:
    _release_capsule_watch()
    _release_touch_actions()
    get_tree().paused = false
    _playing = false
    _player = null
    _pause_button = null
    _pause_overlay = null
    _status_label = null
    _message_label = null
    _power_label = null
    _level_progress = null
    _virtual_joystick = null
    _message_generation += 1
    for child in get_children():
        if child == _audio:
            continue
        remove_child(child)
        child.queue_free()


func _make_backdrop(texture_path: String = "") -> void:
    var layer := CanvasLayer.new()
    layer.layer = -10
    add_child(layer)
    var base := ColorRect.new()
    base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    base.color = Color("78c9ef")
    layer.add_child(base)
    var backdrop := TextureRect.new()
    backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    if texture_path != "":
        backdrop.texture = load(texture_path)
    layer.add_child(backdrop)


func _make_level_backdrop() -> void:
    var layer := CanvasLayer.new()
    layer.layer = -10
    add_child(layer)
    var base := ColorRect.new()
    base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    base.color = Color("78c9ef")
    layer.add_child(base)
    for item in [
        ["res://assets/environment/backgrounds/skybox.png", Color.WHITE],
        ["res://assets/environment/backgrounds/snow_panorama.png", Color(1, 1, 1, 0.82)],
        ["res://assets/environment/backgrounds/snowy_trees.png", Color(1, 1, 1, 0.76)]
    ]:
        var backdrop := TextureRect.new()
        backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
        backdrop.texture = load(item[0])
        backdrop.modulate = item[1]
        layer.add_child(backdrop)


func _make_ui_root() -> VBoxContainer:
    _screen_layer = CanvasLayer.new()
    add_child(_screen_layer)
    var panel := PanelContainer.new()
    panel.set_anchors_preset(Control.PRESET_CENTER)
    panel.position = Vector2(-300, -300)
    panel.size = Vector2(600, 600)
    panel.add_theme_stylebox_override("panel", UiTheme.panel_style())
    _screen_layer.add_child(panel)
    var root := VBoxContainer.new()
    root.alignment = BoxContainer.ALIGNMENT_CENTER
    root.add_theme_constant_override("separation", 18)
    panel.add_child(root)
    return root


func _make_button(text: String, callback: Callable, primary: bool = true) -> Button:
    var button := Button.new()
    button.text = text
    UiTheme.apply_button(button, primary)
    button.pressed.connect(callback)
    button.pressed.connect(func(): _haptic("impactLight"))
    return button


func _show_title() -> void:
    _clear_screen()
    _audio.play_music("world")
    _make_backdrop("res://assets/environment/backgrounds/icy_island.png")
    var root := _make_ui_root()
    var logo := TextureRect.new()
    logo.texture = load("res://assets/ui/logo.png")
    logo.custom_minimum_size = Vector2(500, 150)
    logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    root.add_child(logo)
    root.add_child(_make_button("开始游戏  Start Game", _show_world))
    root.add_child(_make_button("设置  Settings", func(): _show_settings("title"), false))
    root.add_child(_make_button("帮助  Help", _show_help, false))
    root.add_child(_make_button("退出  Exit", func(): HtyfSdk.call_close_app(), false))
    var status := Label.new()
    status.text = "冰雪冒险 · Godot 4.7 · HTYF\nIcy platform adventure"
    status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status.add_theme_color_override("font_color", UiTheme.NAVY)
    status.add_theme_font_size_override("font_size", 17)
    root.add_child(status)


func _show_settings(return_to: String) -> void:
    _clear_screen()
    _audio.play_music("world")
    _make_backdrop("res://assets/environment/backgrounds/icy_island.png")
    var root := _make_ui_root()
    var title := Label.new()
    title.text = "设置  Settings"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    UiTheme.add_title_style(title, 38)
    root.add_child(title)
    _add_settings_controls(root)
    var back_callback: Callable = _show_world if return_to == "world" else _show_title
    root.add_child(_make_button("返回  Back", back_callback, false))


func _add_settings_controls(parent: VBoxContainer) -> void:
    parent.add_child(_make_volume_row("音乐  Music", float(_progress.music_volume), func(value: float):
        _progress.music_volume = value
        _audio.set_music_volume(value)
        _save_progress()
    ))
    parent.add_child(_make_volume_row("音效  Sound", float(_progress.sfx_volume), func(value: float):
        _progress.sfx_volume = value
        _audio.set_sfx_volume(value)
        _audio.play_sfx("coin")
        _save_progress()
    ))
    var haptics := CheckButton.new()
    haptics.text = "触觉反馈  Haptics"
    haptics.button_pressed = bool(_progress.haptics)
    haptics.custom_minimum_size = Vector2(420, 54)
    haptics.add_theme_font_size_override("font_size", 21)
    haptics.add_theme_color_override("font_color", UiTheme.NAVY)
    haptics.add_theme_color_override("font_hover_color", UiTheme.NAVY)
    haptics.add_theme_color_override("font_pressed_color", UiTheme.NAVY)
    haptics.add_theme_color_override("font_hover_pressed_color", UiTheme.NAVY)
    haptics.add_theme_color_override("font_focus_color", UiTheme.NAVY)
    haptics.toggled.connect(func(enabled: bool):
        _progress.haptics = enabled
        _save_progress()
        if enabled:
            _haptic("impactMedium")
    )
    parent.add_child(haptics)


func _make_volume_row(label_text: String, value: float, callback: Callable) -> VBoxContainer:
    var row := VBoxContainer.new()
    row.add_theme_constant_override("separation", 4)
    var label := Label.new()
    label.text = label_text
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.add_theme_font_size_override("font_size", 20)
    label.add_theme_color_override("font_color", UiTheme.NAVY)
    row.add_child(label)
    var slider := HSlider.new()
    slider.custom_minimum_size = Vector2(420, 44)
    slider.min_value = 0.0
    slider.max_value = 1.0
    slider.step = 0.05
    slider.value = value
    slider.value_changed.connect(callback)
    row.add_child(slider)
    return row


func _show_help() -> void:
    _clear_screen()
    _audio.play_music("world")
    _make_backdrop("res://assets/environment/backgrounds/icy_island.png")
    var root := _make_ui_root()
    var title := Label.new()
    title.text = "玩法帮助  How to Play"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    UiTheme.add_title_style(title, 36)
    root.add_child(title)
    var help := Label.new()
    help.text = "移动：左侧摇杆 / A/D / 方向键  ·  Move: left stick / A/D / arrows\n跳跃：右侧跳跃键 / 空格 / ↑  ·  Jump: right button / Space / ↑\n奔跑/能力：右侧行动键 / Shift  ·  Run/Power: right button / Shift\n\n左下区域任意位置按住并拖动；移出底盘也会持续跟踪，松手归零。\n踩雪球和弹跳怪，探索高处秘密，并到达终点。\n大企鹅可碎砖；火球和冰弹会落地反弹。\n冰弹冻结敌人；接触冰冻敌人可踢出冰块。\n\nHold and drag anywhere in the lower-left zone; release to stop.\nStomp Snowballs and Jumpy, explore high secrets, and reach the goal.\nBig Tux breaks bricks. Projectiles bounce; ice freezes enemies.\nTouch frozen enemies to kick them."
    help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    help.add_theme_font_size_override("font_size", 19)
    help.add_theme_color_override("font_color", UiTheme.NAVY)
    help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    help.custom_minimum_size = Vector2(500, 300)
    root.add_child(help)
    root.add_child(_make_button("返回  Back", _show_title, false))


func _show_world() -> void:
    _clear_screen()
    _audio.play_music("world")
    _make_backdrop("res://assets/environment/backgrounds/icy_island.png")
    var root := _make_ui_root()
    var title := Label.new()
    title.text = "冰雪岛  Icy Island"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    UiTheme.add_title_style(title)
    root.add_child(title)
    var progress_text := Label.new()
    progress_text.text = "累计金币 %d  ·  最佳本关 %d" % [int(_progress.coins), int(_progress.best_coins)]
    progress_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    progress_text.add_theme_color_override("font_color", UiTheme.NAVY)
    progress_text.add_theme_font_size_override("font_size", 18)
    root.add_child(progress_text)
    var suffix := "  ✓" if _progress.welcome_complete else ""
    root.add_child(_make_button("欢迎来到南极洲" + suffix + "\nWelcome to Antarctica", _start_level.bind("welcome")))
    var journey_suffix := "  ✓" if _progress.journey_complete else ""
    var journey := _make_button("旅程开始" + journey_suffix + "\nThe Journey Begins", _start_level.bind("journey"), bool(_progress.welcome_complete))
    journey.disabled = !bool(_progress.welcome_complete)
    if journey.disabled:
        journey.text += "  🔒"
        journey.tooltip_text = "完成第一关后解锁  Complete level 1 to unlock"
    root.add_child(journey)
    root.add_child(_make_button("返回  Back", _show_title, false))


func _start_level(level_id: String = "welcome") -> void:
    if !LEVELS.has(level_id):
        level_id = "welcome"
    if level_id == "journey" and !bool(_progress.welcome_complete):
        _show_world()
        return
    _active_level_id = level_id
    _clear_screen()
    _audio.play_music("level")
    _playing = true
    _lives = 3
    _level_coins = 0
    _checkpoint_active = false
    _elapsed = 0.0
    _active_fireballs = 0
    _blocks_broken = 0
    _freeze_hits = 0
    _enemies_defeated = 0
    _projectile_hits = 0
    _secrets_found = 0
    _make_level_backdrop()
    var terrain := SourceLevelTerrainScript.new()
    add_child(terrain)
    var data: Dictionary = terrain.load_from_json(String(LEVELS[level_id].path))
    if data.is_empty():
        _show_world()
        return
    var level_size := terrain.pixel_size()
    _level_width = level_size.x
    _level_height = level_size.y
    var spawn := terrain.first_object("spawnpoint", "name", "main")
    _spawn_position = Vector2(float(spawn.get("x", 96)), float(spawn.get("y", 640)))
    _player = TuxControllerScript.new()
    _player.position = _spawn_position
    _player.death_y = _level_height + 128.0
    _player.died.connect(_on_player_died)
    _player.fire_requested.connect(_on_fire_requested)
    _player.ice_requested.connect(_on_ice_requested)
    _player.jumped.connect(func(): _audio.play_sfx("jump"))
    _player.hurt_received.connect(func():
        _audio.play_sfx("hurt")
        _haptic("notificationWarning")
    )
    _player.power_changed.connect(func(_power_name: String): _update_status())
    add_child(_player)
    var camera := Camera2D.new()
    camera.position = Vector2(280, -180)
    camera.limit_left = 0
    camera.limit_right = int(_level_width)
    camera.limit_top = 0
    camera.limit_bottom = int(_level_height)
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 7.0
    _player.add_child(camera)
    _populate_source_objects(terrain.gameplay_objects())
    _build_hud()
    _show_tutorial("原版关卡 %d/%d · 跟随摇杆可持续拖动\nOriginal level %d/%d · the stick follows long drags" % [1 if level_id == "welcome" else 2, LEVELS.size(), 1 if level_id == "welcome" else 2, LEVELS.size()])


func _populate_source_objects(objects: Array) -> void:
    for item in objects:
        var kind := String(item.get("kind", ""))
        var position_value := Vector2(float(item.get("x", 0)), float(item.get("y", 0)))
        match kind:
            "coin":
                _make_coin(position_value)
            "bonusblock":
                _make_bonus_block(position_value)
            "weak_block":
                _make_breakable_brick(position_value)
            "snowball", "mrbomb":
                _make_snowball(position_value)
            "smartball", "smartblock", "mriceblock":
                _make_smartball(position_value)
            "jumpy":
                _make_jumpy(position_value)
            "spiky", "sspiky":
                _make_spiky(position_value, kind == "sspiky")
            "stalactite":
                _make_stalactite(position_value)
            "secretarea":
                var size_value := Vector2(float(item.get("width", 128)), float(item.get("height", 160)))
                _make_secret_area(position_value + size_value * 0.5, size_value)
            "firefly":
                _make_checkpoint(position_value)
            "sequencetrigger":
                if String(item.get("sequence", "")) == "endsequence":
                    _make_goal(Vector2(position_value.x, float(item.get("height", 704)) * 0.5))
            "infoblock":
                _make_tutorial_trigger(position_value, "探索、跳跃并留意隐藏路线\nExplore, jump, and watch for hidden routes")


func _make_platform(center: Vector2, size: Vector2, color: Color) -> void:
    var body := StaticBody2D.new()
    body.position = center
    var collision := CollisionShape2D.new()
    var rectangle := RectangleShape2D.new()
    rectangle.size = size
    collision.shape = rectangle
    body.add_child(collision)
    var polygon := Polygon2D.new()
    polygon.polygon = PackedVector2Array([Vector2(-size.x/2, -size.y/2), Vector2(size.x/2, -size.y/2), Vector2(size.x/2, size.y/2), Vector2(-size.x/2, size.y/2)])
    polygon.color = color
    body.add_child(polygon)
    add_child(body)


func _make_coin(position_value: Vector2) -> void:
    var coin := Area2D.new()
    coin.position = position_value
    var collision := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 20.0
    collision.shape = shape
    coin.add_child(collision)
    var polygon := Polygon2D.new()
    var points := PackedVector2Array()
    for index in range(16):
        points.append(Vector2.RIGHT.rotated(TAU * index / 16.0) * 20.0)
    polygon.polygon = points
    polygon.color = Color("ffd83d")
    coin.add_child(polygon)
    coin.body_entered.connect(func(body: Node):
        if body == _player:
            _progress.coins = int(_progress.coins) + 1
            _level_coins += 1
            _save_progress()
            _update_status()
            _audio.play_sfx("coin")
            coin.queue_free()
    )
    add_child(coin)


func _make_snowball(position_value: Vector2) -> void:
    var enemy := SnowballEnemyScript.new()
    enemy.position = position_value
    enemy.freeze_changed.connect(_on_enemy_freeze_changed)
    enemy.defeated.connect(_on_enemy_defeated)
    enemy.ice_kicked.connect(_on_ice_kicked)
    enemy.ice_shattered.connect(_on_ice_shattered)
    add_child(enemy)


func _make_smartball(position_value: Vector2) -> void:
    var enemy := SmartballEnemyScript.new()
    enemy.position = position_value
    enemy.freeze_changed.connect(_on_enemy_freeze_changed)
    enemy.defeated.connect(_on_enemy_defeated)
    enemy.ice_kicked.connect(_on_ice_kicked)
    enemy.ice_shattered.connect(_on_ice_shattered)
    add_child(enemy)


func _make_jumpy(position_value: Vector2) -> void:
    var enemy := JumpyEnemyScript.new()
    enemy.position = position_value
    enemy.target = _player
    enemy.freeze_changed.connect(_on_enemy_freeze_changed)
    enemy.defeated.connect(_on_enemy_defeated)
    enemy.ice_kicked.connect(_on_ice_kicked)
    enemy.ice_shattered.connect(_on_ice_shattered)
    add_child(enemy)


func _make_spiky(position_value: Vector2, sleeping: bool) -> void:
    var enemy := SpikyEnemyScript.new()
    enemy.position = position_value
    enemy.sleeping = sleeping
    enemy.defeated.connect(_on_enemy_defeated)
    add_child(enemy)


func _make_stalactite(position_value: Vector2) -> void:
    var hazard := StalactiteHazardScript.new()
    hazard.position = position_value
    add_child(hazard)


func _make_secret_area(position_value: Vector2, area_size: Vector2 = SecretAreaScript.AREA_SIZE) -> void:
    var secret := SecretAreaScript.new()
    secret.position = position_value
    secret.area_size = area_size
    secret.discovered.connect(func():
        _secrets_found += 1
        _audio.play_sfx("secret")
        _haptic("notificationSuccess")
        _update_status()
        _show_tutorial("发现秘密区域！  秘密 %d/%d\nYou found a secret area!  Secrets %d/%d" % [_secrets_found, _secret_total, _secrets_found, _secret_total])
    )
    add_child(secret)


func _on_enemy_freeze_changed(frozen: bool) -> void:
    if frozen:
        _freeze_hits += 1
        _audio.play_sfx("freeze")
        _haptic("impactMedium")


func _on_enemy_defeated() -> void:
    _enemies_defeated += 1


func _on_ice_kicked() -> void:
    _audio.play_sfx("ice_kick")
    _haptic("impactMedium")


func _on_ice_shattered() -> void:
    _audio.play_sfx("ice_crash")
    _haptic("impactHeavy")


func _make_bonus_block(position_value: Vector2) -> void:
    var block := BonusBlockScript.new()
    block.position = position_value
    block.coin_released.connect(func():
        _progress.coins = int(_progress.coins) + 1
        _level_coins += 1
        _save_progress()
        _update_status()
        _audio.play_sfx("coin")
        _haptic("impactLight")
    )
    add_child(block)


func _make_powerup(position_value: Vector2, kind: String) -> void:
    var powerup := PowerupScript.new()
    powerup.position = position_value
    powerup.kind = kind
    powerup.collected.connect(func(collected_kind: String):
        _audio.play_sfx("grow")
        _haptic("notificationSuccess")
        var message := "企鹅长大了，可以顶碎砖块\nBig Tux can break bricks"
        if collected_kind == "fire":
            message = "获得火焰能力！行动键可以发射\nFire power! ACTION now shoots"
        elif collected_kind == "ice":
            message = "获得冰冻能力！行动键发射冰弹\nIce power! ACTION freezes enemies"
        _show_tutorial(message)
        _update_status()
    )
    add_child(powerup)


func _make_breakable_brick(position_value: Vector2) -> void:
    var brick := BreakableBrickScript.new()
    brick.position = position_value
    brick.broken.connect(func():
        _blocks_broken += 1
        _audio.play_sfx("brick")
        _haptic("impactMedium")
        _update_status()
    )
    add_child(brick)


func _on_fire_requested(origin: Vector2, direction: float) -> void:
    if _active_fireballs >= 2:
        return
    var fireball := FireballScript.new()
    fireball.global_position = origin
    fireball.direction = direction
    fireball.removed.connect(func(): _active_fireballs = maxi(_active_fireballs - 1, 0))
    fireball.hit_target.connect(_on_projectile_hit)
    fireball.bounced.connect(_on_projectile_bounced)
    _active_fireballs += 1
    add_child(fireball)
    _audio.play_sfx("shoot")
    _haptic("impactLight")


func _on_ice_requested(origin: Vector2, direction: float) -> void:
    if _active_fireballs >= 2:
        return
    var iceball := IceballScript.new()
    iceball.global_position = origin
    iceball.direction = direction
    iceball.removed.connect(func(): _active_fireballs = maxi(_active_fireballs - 1, 0))
    iceball.hit_target.connect(_on_projectile_hit)
    iceball.bounced.connect(_on_projectile_bounced)
    _active_fireballs += 1
    add_child(iceball)
    _audio.play_sfx("shoot")
    _haptic("impactLight")


func _on_projectile_hit() -> void:
    _projectile_hits += 1
    _update_status()


func _on_projectile_bounced() -> void:
    _audio.play_sfx("ice_kick")


func _make_tutorial_trigger(position_value: Vector2, message: String) -> void:
    var trigger := Area2D.new()
    trigger.position = position_value
    trigger.collision_layer = 0
    trigger.collision_mask = 1
    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(180, 180)
    collision.shape = shape
    trigger.add_child(collision)
    trigger.body_entered.connect(func(body: Node):
        if body == _player:
            _show_tutorial(message)
            trigger.queue_free()
    )
    add_child(trigger)


func _make_checkpoint(position_value: Vector2) -> void:
    var checkpoint := Area2D.new()
    checkpoint.position = position_value
    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(56, 150)
    collision.shape = shape
    checkpoint.add_child(collision)
    var flag := Polygon2D.new()
    flag.polygon = PackedVector2Array([Vector2(-4, 75), Vector2(4, 75), Vector2(4, -75), Vector2(48, -55), Vector2(4, -35), Vector2(-4, -35)])
    flag.color = Color("ffbd45")
    checkpoint.add_child(flag)
    checkpoint.body_entered.connect(func(body: Node):
        if body == _player and !_checkpoint_active:
            _checkpoint_active = true
            _spawn_position = Vector2(position_value.x, 580)
            flag.color = Color("59db72")
            _audio.play_sfx("lifeup")
            _haptic("notificationSuccess")
            _update_status()
    )
    add_child(checkpoint)


func _make_goal(position_value: Vector2) -> void:
    var goal := Area2D.new()
    goal.position = position_value
    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(80, 220)
    collision.shape = shape
    goal.add_child(collision)
    var pole := Polygon2D.new()
    pole.polygon = PackedVector2Array([Vector2(-5, -110), Vector2(5, -110), Vector2(5, 110), Vector2(-5, 110)])
    pole.color = Color.WHITE
    goal.add_child(pole)
    goal.body_entered.connect(func(body: Node):
        if body == _player:
            _complete_level()
    )
    add_child(goal)


func _build_hud() -> void:
    var viewport_size := get_viewport_rect().size
    _hud_layer = CanvasLayer.new()
    _hud_layer.layer = 20
    add_child(_hud_layer)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _hud_layer.add_child(root)
    _status_label = Label.new()
    _status_label.position = Vector2(24, 18)
    _status_label.size = Vector2(520, 62)
    _status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    _status_label.add_theme_font_size_override("font_size", 18)
    _status_label.add_theme_color_override("font_color", UiTheme.NAVY)
    _status_label.add_theme_stylebox_override("normal", UiTheme.panel_style(Color(0.96, 0.99, 1, 0.9), 14))
    root.add_child(_status_label)
    _update_status()
    _level_progress = ProgressBar.new()
    _level_progress.position = Vector2(550, 34)
    _level_progress.size = Vector2(230, 28)
    _level_progress.max_value = 1.0
    _level_progress.show_percentage = false
    _level_progress.add_theme_stylebox_override("background", UiTheme.panel_style(Color(0.92, 0.97, 1, 0.85), 10))
    _level_progress.add_theme_stylebox_override("fill", UiTheme.panel_style(UiTheme.GOLD, 10))
    root.add_child(_level_progress)
    _message_label = Label.new()
    _message_label.position = Vector2(340, 86)
    _message_label.size = Vector2(600, 82)
    _message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    _message_label.add_theme_font_size_override("font_size", 21)
    _message_label.add_theme_color_override("font_color", Color("173047"))
    var message_style := StyleBoxFlat.new()
    message_style.bg_color = Color(1, 1, 1, 0.88)
    message_style.corner_radius_top_left = 14
    message_style.corner_radius_top_right = 14
    message_style.corner_radius_bottom_left = 14
    message_style.corner_radius_bottom_right = 14
    _message_label.add_theme_stylebox_override("normal", message_style)
    _message_label.hide()
    root.add_child(_message_label)
    _pause_button = Button.new()
    _pause_button.text = "Ⅱ"
    UiTheme.apply_button(_pause_button)
    _pause_button.custom_minimum_size = Vector2(60, 60)
    _pause_button.size = Vector2(60, 60)
    _pause_button.position = Vector2(viewport_size.x - 72, 16)
    _pause_button.add_theme_font_size_override("font_size", 28)
    _pause_button.pressed.connect(_toggle_pause)
    root.add_child(_pause_button)
    _virtual_joystick = VirtualJoystickScript.new()
    _virtual_joystick.position = Vector2(12, viewport_size.y - 246)
    _virtual_joystick.size = Vector2(310, 234)
    _virtual_joystick.pressed.connect(func(): _haptic("impactLight"))
    root.add_child(_virtual_joystick)
    _make_touch_button(root, "jump", Vector2(viewport_size.x - 104, viewport_size.y - 126), "跳\nJUMP", 60.0, Color("ee9e2f"))
    _make_touch_button(root, "action", Vector2(viewport_size.x - 252, viewport_size.y - 96), "行动\nACTION", 54.0, Color("176898"))
    _capsule_unsubscribe = HtyfSdk.watch_menu_button_rect(_on_capsule_changed, root)


func _make_touch_button(parent: Control, action: String, center: Vector2, label_text: String, visual_radius: float, fill_color: Color) -> void:
    var button := TouchScreenButton.new()
    button.action = action
    button.position = center
    button.passby_press = true
    var shape := CircleShape2D.new()
    # Larger invisible target keeps a moving thumb registered.
    shape.radius = visual_radius + 12.0
    button.shape = shape
    button.shape_visible = false
    parent.add_child(button)
    var outer := Polygon2D.new()
    outer.polygon = _circle_points(visual_radius + 5.0)
    outer.color = Color(1, 1, 1, 0.24)
    button.add_child(outer)
    var backing := Polygon2D.new()
    backing.polygon = _circle_points(visual_radius)
    backing.color = Color(fill_color, 0.86)
    button.add_child(backing)
    var label := Label.new()
    label.text = label_text
    label.position = Vector2(-45, -30)
    label.size = Vector2(90, 60)
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    label.add_theme_font_size_override("font_size", 18)
    label.add_theme_color_override("font_color", Color.WHITE)
    label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.35))
    label.add_theme_constant_override("shadow_offset_y", 2)
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    button.add_child(label)
    button.pressed.connect(func():
        backing.color = Color("ffbd45")
        outer.color = Color(1, 1, 1, 0.52)
        backing.scale = Vector2(0.92, 0.92)
        label.scale = Vector2(0.94, 0.94)
        _haptic("impactLight")
    )
    button.released.connect(func():
        backing.color = Color(fill_color, 0.86)
        outer.color = Color(1, 1, 1, 0.24)
        backing.scale = Vector2.ONE
        label.scale = Vector2.ONE
    )


func _circle_points(radius: float, segments: int = 32) -> PackedVector2Array:
    var points := PackedVector2Array()
    for index in range(segments):
        points.append(Vector2.RIGHT.rotated(TAU * index / float(segments)) * radius)
    return points


func _on_capsule_changed(result: Dictionary) -> void:
    if _pause_button == null:
        return
    _pause_button.position = Vector2(get_viewport_rect().size.x - 72, 16)
    var capsule := CapsuleAvoidanceScript.parse_rect(result)
    var element := Rect2(_pause_button.position, _pause_button.size)
    _pause_button.position.x = CapsuleAvoidanceScript.avoid_to_left(element, capsule)


func _toggle_pause() -> void:
    if !_playing:
        return
    get_tree().paused = !get_tree().paused
    if get_tree().paused:
        _release_touch_actions()
        _show_pause_overlay()
    elif _pause_overlay != null:
        _pause_overlay.queue_free()
        _pause_overlay = null


func _show_pause_overlay() -> void:
    _remove_pause_overlay()
    _pause_overlay = Control.new()
    _pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
    _pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _hud_layer.add_child(_pause_overlay)
    var shade := ColorRect.new()
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color(0, 0, 0, 0.62)
    _pause_overlay.add_child(shade)
    var card := PanelContainer.new()
    card.position = get_viewport_rect().size * 0.5 - Vector2(240, 245)
    card.size = Vector2(480, 490)
    card.add_theme_stylebox_override("panel", UiTheme.panel_style())
    _pause_overlay.add_child(card)
    var panel := VBoxContainer.new()
    panel.alignment = BoxContainer.ALIGNMENT_CENTER
    panel.add_theme_constant_override("separation", 14)
    card.add_child(panel)
    var title := Label.new()
    title.text = "暂停  Paused"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    UiTheme.add_title_style(title, 36)
    panel.add_child(title)
    panel.add_child(_make_button("继续  Continue", _toggle_pause))
    panel.add_child(_make_button("设置  Settings", _show_pause_settings, false))
    panel.add_child(_make_button("重开关卡  Restart Level", _restart_level, false))
    panel.add_child(_make_button("返回地图  World Map", _show_world, false))


func _show_pause_settings() -> void:
    _remove_pause_overlay()
    _pause_overlay = Control.new()
    _pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
    _pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _hud_layer.add_child(_pause_overlay)
    var shade := ColorRect.new()
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color(0, 0, 0, 0.62)
    _pause_overlay.add_child(shade)
    var card := PanelContainer.new()
    card.position = get_viewport_rect().size * 0.5 - Vector2(260, 270)
    card.size = Vector2(520, 540)
    card.add_theme_stylebox_override("panel", UiTheme.panel_style())
    _pause_overlay.add_child(card)
    var panel := VBoxContainer.new()
    panel.alignment = BoxContainer.ALIGNMENT_CENTER
    panel.add_theme_constant_override("separation", 14)
    card.add_child(panel)
    var title := Label.new()
    title.text = "设置  Settings"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    UiTheme.add_title_style(title, 36)
    panel.add_child(title)
    _add_settings_controls(panel)
    panel.add_child(_make_button("返回暂停页  Back", _show_pause_overlay, false))


func _remove_pause_overlay() -> void:
    if _pause_overlay == null:
        return
    if _pause_overlay.get_parent() != null:
        _pause_overlay.get_parent().remove_child(_pause_overlay)
    _pause_overlay.queue_free()
    _pause_overlay = null


func _restart_level() -> void:
    get_tree().paused = false
    _start_level(_active_level_id)


func _on_player_died() -> void:
    if !_playing:
        return
    _lives -= 1
    _update_status()
    _audio.play_sfx("fall")
    _haptic("notificationError")
    await get_tree().create_timer(0.55).timeout
    if !_playing or _player == null:
        return
    if _lives <= 0:
        _show_result(false)
    else:
        _player.respawn(_spawn_position)


func _update_status() -> void:
    if _status_label == null:
        return
    var checkpoint_text := " · 检查点" if _checkpoint_active else ""
    var power_text := "小企鹅"
    if _player != null:
        power_text = {"small": "小企鹅", "big": "大企鹅", "fire": "火焰", "ice": "冰冻"}.get(_player.get_power_name(), "小企鹅")
    _status_label.text = "生命 %d · 金币 %d · 秘密 %d/%d\n命中 %d · %s · %02d:%02d%s" % [_lives, _level_coins, _secrets_found, _secret_total, _projectile_hits, power_text, int(_elapsed) / 60, int(_elapsed) % 60, checkpoint_text]


func _show_tutorial(message: String) -> void:
    if _message_label == null:
        return
    _message_generation += 1
    var generation := _message_generation
    _message_label.text = message
    _message_label.show()
    await get_tree().create_timer(3.2).timeout
    if generation == _message_generation and is_instance_valid(_message_label):
        _message_label.hide()


func _complete_level() -> void:
    _progress[String(LEVELS[_active_level_id].complete_key)] = true
    _progress.best_coins = maxi(int(_progress.best_coins), _level_coins)
    if float(_progress.best_time) <= 0.0 or _elapsed < float(_progress.best_time):
        _progress.best_time = _elapsed
    _save_progress()
    _playing = false
    _audio.play_sfx("leveldone")
    _haptic("notificationSuccess")
    _show_result(true)


func _show_result(success: bool) -> void:
    var coins := _level_coins
    var elapsed := _elapsed
    var broken := _blocks_broken
    var frozen := _freeze_hits
    var defeated := _enemies_defeated
    var projectile_hits := _projectile_hits
    var secrets := _secrets_found
    _clear_screen()
    _audio.play_music("world")
    _make_backdrop("res://assets/environment/backgrounds/icy_island.png")
    var root := _make_ui_root()
    var title := Label.new()
    title.text = "关卡完成  Level Complete" if success else "挑战结束  Game Over"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    UiTheme.add_title_style(title, 38)
    root.add_child(title)
    var summary := Label.new()
    summary.text = "金币 %d  ·  秘密 %d/%d\n击败 %d  ·  冻结 %d\n砖块 %d  ·  命中 %d  ·  时间 %02d:%02d" % [coins, secrets, _secret_total, defeated, frozen, broken, projectile_hits, int(elapsed) / 60, int(elapsed) % 60]
    summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    summary.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    summary.custom_minimum_size = Vector2(500, 88)
    summary.add_theme_font_size_override("font_size", 21)
    summary.add_theme_color_override("font_color", UiTheme.NAVY)
    root.add_child(summary)
    if success and _active_level_id == "welcome":
        root.add_child(_make_button("下一关  Next Level", _start_level.bind("journey")))
    root.add_child(_make_button("再试一次  Play Again", _start_level.bind(_active_level_id)))
    root.add_child(_make_button("返回冰雪岛  Icy Island", _show_world, false))


func _on_host_lifecycle(what: int) -> void:
    if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _playing and !get_tree().paused:
        _toggle_pause()


func _release_capsule_watch() -> void:
    if _capsule_unsubscribe.is_valid():
        _capsule_unsubscribe.call()
    _capsule_unsubscribe = Callable()


func _release_touch_actions() -> void:
    if is_instance_valid(_virtual_joystick):
        _virtual_joystick.release()
    for action in ["move_left", "move_right", "jump", "action"]:
        Input.action_release(action)


func _haptic(style: String) -> void:
    if bool(_progress.haptics):
        HtyfSdk.call_trigger_haptic(style)


func _load_progress() -> void:
    if !FileAccess.file_exists(SAVE_PATH):
        return
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        return
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    if typeof(parsed) == TYPE_DICTIONARY:
        _progress.welcome_complete = bool(parsed.get("welcome_complete", false))
        _progress.journey_complete = bool(parsed.get("journey_complete", false))
        _progress.coins = maxi(int(parsed.get("coins", 0)), 0)
        _progress.best_coins = maxi(int(parsed.get("best_coins", 0)), 0)
        _progress.best_time = maxf(float(parsed.get("best_time", 0.0)), 0.0)
        _progress.music_volume = clampf(float(parsed.get("music_volume", 0.65)), 0.0, 1.0)
        _progress.sfx_volume = clampf(float(parsed.get("sfx_volume", 0.8)), 0.0, 1.0)
        _progress.haptics = bool(parsed.get("haptics", true))


func _save_progress() -> void:
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file == null:
        push_error("无法保存 SuperTux 进度: " + str(FileAccess.get_open_error()))
        return
    file.store_string(JSON.stringify(_progress))
