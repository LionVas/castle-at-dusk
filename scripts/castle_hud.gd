extends CanvasLayer

const Player := preload("res://scripts/player.gd")

var _player: Player

@onready var heading: Label = $Top/Heading
@onready var direction: Label = $Top/Direction
@onready var time_of_day: Label = $Time/Label
@onready var help: Label = $Help/Label
@onready var finish: PanelContainer = $Finish
@onready var health_bar: ProgressBar = $Top/Health/Bar
@onready var health_label: Label = $Top/Health/Value
@onready var feed_icon: TextureRect = $Feed/Row/Icon
@onready var feed_shade: ColorRect = $Feed/Row/Icon/Shade
@onready var feed_seconds: Label = $Feed/Row/Seconds


func configure(chapter: int, title: String, objective: String, has_windows: bool) -> void:
	heading.text = "%02d / 05   %s" % [chapter, title]
	direction.text = objective
	$Time.visible = has_windows
	if has_windows:
		help.text += "  ·  T День / ночь"
		CastleClock.light_changed.connect(_update_clock)
		_update_clock(CastleClock.night)


func _update_clock(night: float) -> void:
	if night < 0.12:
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
	_process(0.0)


func _process(_delta: float) -> void:
	if not is_instance_valid(_player):
		return
	var remaining := _player.feed_cooldown_remaining
	var fraction := clampf(remaining / Player.FEED_COOLDOWN, 0.0, 1.0)
	feed_shade.size = Vector2(feed_icon.size.x, feed_icon.size.y * fraction)
	feed_seconds.text = "%d с" % ceili(remaining) if remaining > 0.0 else ""
