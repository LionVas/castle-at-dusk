extends CanvasLayer


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		visible = not get_tree().paused
		get_tree().paused = visible


func _exit_tree() -> void:
	if visible:
		get_tree().paused = false
