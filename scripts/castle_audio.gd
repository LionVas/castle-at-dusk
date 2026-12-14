extends Node

const AUDIO_DIR := "res://assets/game/audio/"
const DUNGEON := "dungeon.ogg"
const JUMP := "jump.ogg"
const LANDING := "landing.wav"
const ARMOR_HIT := "armor_plate_hit.ogg"
const KNIGHT_LANDING := "knight_landing.wav"
const BLADE_CLASH := "blade_clash.wav"
const HEAVY_SWING := "swing_heavy.wav"
const LIGHT_SWINGS := ["swing_light_1.wav", "swing_light_2.wav"]
const VAMPIRE_HIT := "vampire_hit.wav"
const HUNTRESS_HURT := "huntress_hurt.wav"
const HUNTRESS_DEFEAT := "huntress_defeat.wav"
const MAGE_HURT := "mage_hurt.wav"
const KINDLE := "kindle.wav"
const FIREBALL := "fireball.wav"
const FIRE_HIT := "fire_hit.wav"
const WARD := "ward.wav"
const WARD_BREAK := "ward_break.wav"
const STEPS := ["step_1.ogg", "step_2.ogg"]
const VOICE_COUNT := 12

var _voices: Array[AudioStreamPlayer2D] = []
var _clips: Dictionary[String, AudioStream] = {}
var _next_voice := 0


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var clips := [
		JUMP, LANDING, ARMOR_HIT, KNIGHT_LANDING, BLADE_CLASH, HEAVY_SWING,
		VAMPIRE_HIT, HUNTRESS_HURT, HUNTRESS_DEFEAT,
		MAGE_HURT, KINDLE, FIREBALL, FIRE_HIT, WARD, WARD_BREAK,
	]
	for clip: String in clips + LIGHT_SWINGS + STEPS:
		_clips[clip] = load(AUDIO_DIR + clip) as AudioStream
	var music := AudioStreamPlayer.new()
	music.name = "BackgroundMusic"
	music.process_mode = Node.PROCESS_MODE_ALWAYS
	var loop := (load(AUDIO_DIR + DUNGEON) as AudioStreamOggVorbis).duplicate() as AudioStreamOggVorbis
	loop.loop = true
	music.stream = loop
	# The original track peaks around -19 dBFS.
	music.volume_db = 8.0
	add_child(music)
	music.play()
	for _index in range(VOICE_COUNT):
		var voice := AudioStreamPlayer2D.new()
		voice.max_distance = 600.0
		add_child(voice)
		_voices.append(voice)


func play_at(at: Vector2, clip: String, volume_db: float, pitch_scale := 1.0) -> void:
	if _voices.is_empty():
		return
	var sound := _voices[_next_voice]
	_next_voice = (_next_voice + 1) % _voices.size()
	sound.stop()
	sound.stream = _clips[clip]
	sound.volume_db = volume_db
	sound.pitch_scale = pitch_scale
	sound.global_position = at
	sound.play()
