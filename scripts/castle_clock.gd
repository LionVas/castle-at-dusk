extends Node

signal light_changed(night: float)

const HOLD_SECONDS := 42.0
const TRANSITION_SECONDS := 2.0
const DAY_THRESHOLD := 0.12

var night := 0.0
var target_night := 0.0
var _phase := 0.0
var _remaining := HOLD_SECONDS


func _process(delta: float) -> void:
	if _phase == target_night:
		_remaining -= delta
		if _remaining <= 0.0:
			toggle()
		return
	_phase = move_toward(_phase, target_night, delta / TRANSITION_SECONDS)
	night = smoothstep(0.0, 1.0, _phase)
	light_changed.emit(night)


func toggle() -> void:
	target_night = 1.0 - target_night
	_remaining = HOLD_SECONDS
