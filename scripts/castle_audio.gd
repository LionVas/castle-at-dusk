extends Node

const DUNGEON := preload("res://assets/game/audio/dungeon.ogg")
const LANDING := preload("res://assets/game/audio/landing.wav")
const ARMOR_HIT := preload("res://assets/game/audio/armor_hit.ogg")
const BODY_HIT := preload("res://assets/game/audio/body_hit.ogg")
const HUNTRESS_HURT := preload("res://assets/game/audio/huntress_hurt.wav")
const HUNTRESS_DEFEAT := preload("res://assets/game/audio/huntress_defeat.wav")
const STEPS := [
	preload("res://assets/game/audio/step_1.ogg"),
	preload("res://assets/game/audio/step_2.ogg"),
]
const VOICE_COUNT := 12

var _voices: Array[AudioStreamPlayer2D] = []
var _next_voice := 0


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var ambience := AudioStreamPlayer.new()
	ambience.name = "DungeonAmbience"
	var loop := DUNGEON.duplicate() as AudioStreamOggVorbis
	loop.loop = true
	ambience.stream = loop
	ambience.volume_db = -29.0
	add_child(ambience)
	ambience.play()
	for _index in range(VOICE_COUNT):
		var voice := AudioStreamPlayer2D.new()
		voice.max_distance = 600.0
		add_child(voice)
		_voices.append(voice)


func play_at(at: Vector2, stream: AudioStream, volume_db: float) -> void:
	if _voices.is_empty():
		return
	var sound := _voices[_next_voice]
	_next_voice = (_next_voice + 1) % _voices.size()
	sound.stop()
	sound.stream = stream
	sound.volume_db = volume_db
	sound.global_position = at
	sound.play()
