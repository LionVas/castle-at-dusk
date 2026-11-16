extends CanvasLayer

@onready var pause_copy: VBoxContainer = $Shade/Center/Card/Copy
@onready var daylight: VBoxContainer = $Shade/Center/Card/Daylight


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		if visible:
			_resume()
		elif not get_tree().paused:
			_set_paused(true)


func show_daylight_hint(day_hp: int, day_heal: int) -> void:
	pause_copy.hide()
	daylight.show()
	daylight.get_node("Body").text = "Днём на этажах с окнами ваш запас здоровья ограничен %d HP. Высасывание крови восстанавливает только %d HP." % [day_hp, day_heal]
	_set_paused(true)
	daylight.get_node("Continue").grab_focus()


func _resume() -> void:
	_set_paused(false)
	daylight.hide()
	pause_copy.show()


func _set_paused(paused: bool) -> void:
	visible = paused
	get_tree().paused = paused


func _exit_tree() -> void:
	if visible:
		get_tree().paused = false
