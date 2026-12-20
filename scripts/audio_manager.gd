class_name GameAudio
extends Node

const MUSIC := {
    "world": preload("res://assets/audio/music/worldmap_ice.ogg"),
    "level": preload("res://assets/audio/music/midday.ogg")
}
const SFX := {
    "jump": preload("res://assets/audio/sfx/jump.wav"),
    "coin": preload("res://assets/audio/sfx/coin.wav"),
    "brick": preload("res://assets/audio/sfx/brick.wav"),
    "shoot": preload("res://assets/audio/sfx/shoot.wav"),
    "hurt": preload("res://assets/audio/sfx/hurt.wav"),
    "fall": preload("res://assets/audio/sfx/fall.wav"),
    "grow": preload("res://assets/audio/sfx/grow.ogg"),
    "lifeup": preload("res://assets/audio/sfx/lifeup.wav"),
    "leveldone": preload("res://assets/audio/sfx/leveldone.ogg"),
    "freeze": preload("res://assets/audio/sfx/freeze.ogg"),
    "ice_kick": preload("res://assets/audio/sfx/ice_kick.wav"),
    "ice_crash": preload("res://assets/audio/sfx/ice_crash.ogg"),
    "secret": preload("res://assets/audio/sfx/secret.ogg")
}

var music_volume := 0.65
var sfx_volume := 0.8
var _music := AudioStreamPlayer.new()
var _sfx_players: Array[AudioStreamPlayer] = []
var _current_music := ""
var _next_sfx := 0


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(_music)
    for index in range(6):
        var player := AudioStreamPlayer.new()
        add_child(player)
        _sfx_players.append(player)
    _apply_volumes()


func set_music_volume(value: float) -> void:
    music_volume = clampf(value, 0.0, 1.0)
    _music.volume_db = volume_to_db(music_volume)


func set_sfx_volume(value: float) -> void:
    sfx_volume = clampf(value, 0.0, 1.0)
    for player in _sfx_players:
        player.volume_db = volume_to_db(sfx_volume)


func play_music(track: String) -> void:
    if track == _current_music and _music.playing:
        return
    if !MUSIC.has(track):
        return
    _current_music = track
    _music.stream = MUSIC[track]
    _music.play()


func play_sfx(sound: String) -> void:
    if !SFX.has(sound) or _sfx_players.is_empty() or sfx_volume <= 0.0:
        return
    var player := _sfx_players[_next_sfx]
    _next_sfx = (_next_sfx + 1) % _sfx_players.size()
    player.stop()
    player.stream = SFX[sound]
    player.play()


func _apply_volumes() -> void:
    set_music_volume(music_volume)
    set_sfx_volume(sfx_volume)


static func volume_to_db(value: float) -> float:
    return -80.0 if value <= 0.001 else linear_to_db(clampf(value, 0.0, 1.0))
