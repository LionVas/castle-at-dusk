extends CanvasLayer

@onready var heading: Label = $Top/Heading
@onready var direction: Label = $Top/Direction
@onready var time_of_day: Label = $Time/Label
@onready var help: Label = $Help/Label
@onready var finish: PanelContainer = $Finish
@onready var health_bar: ProgressBar = $Top/Health/Bar
@onready var health_label: Label = $Top/Health/Value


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
