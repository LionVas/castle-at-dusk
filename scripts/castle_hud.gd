extends CanvasLayer

const Player := preload("res://scripts/player.gd")

var _player: Player

@onready var time_of_day: Label = $Time/Label
@onready var finish: PanelContainer = $Finish
@onready var health_bar: ProgressBar = $Top/Health/Bar
@onready var health_label: Label = $Top/Health/Value
@onready var attack_icon: TextureProgressBar = $Abilities/Attack/Icon
@onready var feed_icon: TextureProgressBar = $Abilities/Feed/Icon


func configure(has_windows: bool) -> void:
	$Time.visible = has_windows
	if has_windows:
		CastleClock.light_changed.connect(_update_clock)
		_update_clock(CastleClock.night)


func _update_clock(night: float) -> void:
	if night < CastleClock.DAY_THRESHOLD:
		time_of_day.text = "ДЕНЬ"
	elif night > 0.88:
		time_of_day.text = "НОЧЬ"
	else:
		time_of_day.text = "СУМЕРКИ"
	time_of_day.modulate = Color("#f6d49f").lerp(Color("#afc7ff"), night)


func show_finish() -> void:
	finish.show()


func update_health(current: int, maximum: int) -> void:
	health_bar.max_value = maximum
	health_bar.value = current
	health_label.text = "%d / %d" % [current, maximum]


func track_player(player: Player) -> void:
	_player = player
	feed_icon.pivot_offset = feed_icon.size * 0.5
	_process(0.0)


func _process(_delta: float) -> void:
	if not is_instance_valid(_player):
		return
	attack_icon.value = _player.attack_readiness()
	feed_icon.value = 1.0 - _player.feed_cooldown_remaining / Player.FEED_COOLDOWN
	var pulse_scale := 1.0
	for enemy in get_tree().get_nodes_in_group(&"enemies"):
		pulse_scale = maxf(pulse_scale, enemy.blood_pulse_scale)
	feed_icon.scale = Vector2.ONE * pulse_scale
