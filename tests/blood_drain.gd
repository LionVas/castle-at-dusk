extends SceneTree

const BASEMENT := "res://scenes/levels/01_basement.tscn"
const Player := preload("res://scripts/player.gd")
const Enemy := preload("res://scripts/melee_enemy.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if not _expect(change_scene_to_file(BASEMENT) == OK, "Load the basement"):
		return
	await scene_changed
	var player: Player = current_scene.get_node("Vampire")
	var tutorial: Enemy = current_scene.get_node("Enemies/CellHuntress")
	var hunter: Enemy = current_scene.get_node("Enemies/PassageHuntress")
	var knight: Enemy = current_scene.get_node("Enemies/ServiceKnight")
	hunter.take_damage(25)
	knight.take_damage(52)
	if not _expect(tutorial.health == 25 and tutorial.max_health == 50 and tutorial.is_drainable()
		and not hunter.is_drainable() and not knight.is_drainable(), "Only the tutorial enemy is eligible on the boundary"):
		return
	hunter.take_damage(1)
	knight.take_damage(1)
	if not _expect(hunter.is_drainable() and knight.is_drainable(), "A huntress at 24 HP and a knight at 22 HP qualify"):
		return
	await _frames(7)
	await _press_feed()
	if not _expect(not tutorial.is_being_drained(), "Right-click out of range does nothing"):
		return
	player.position = tutorial.position - Vector2(32, 0)
	await _frames(90)
	if not _expect(player.health == 100 and tutorial.health == 25, "The nearby tutorial huntress stays passive"):
		return
	player.position = tutorial.position - Vector2(32, 0)
	await _frames(2)
	player.take_damage(35)
	player.velocity.x = 96.0
	await _press_feed()
	if not _expect(tutorial.is_being_drained() and player._feed_target == tutorial
		and player.health == 65 and is_zero_approx(player.velocity.x), "Right-click stops the player and starts the channel"):
		return
	var channel_x := player.position.x
	Input.action_press(&"move_right")
	await _frames(4)
	Input.action_release(&"move_right")
	if not _expect(is_equal_approx(player.position.x, channel_x), "Movement input does not break the channel"):
		return
	player.take_damage(2)
	if not _expect(not tutorial.is_being_drained() and player.feed_cooldown_remaining == 0.0,
		"Damage interrupts the channel and releases the target"):
		return
	await _press_feed()
	await _frames(30)
	if not _expect(tutorial.health == 0 and tutorial.collision_layer == 0 and player.health == 73
		and player.feed_cooldown_remaining > 6.9, "Completion defeats the target, heals 10 HP and starts a seven-second cooldown"):
		return
	var hud := current_scene.get_node("HUD")
	var shade: ColorRect = hud.get_node("Feed/Row/Icon/Shade")
	var label: Label = hud.get_node("Feed/Row/Seconds")
	var first_height := shade.size.y
	if not _expect(first_height > 0.0 and label.text == "7 с", "The HUD displays the cooldown"):
		return

	hunter.position = tutorial.position + Vector2(2, 0)
	hunter.passive = true
	await _frames(8)
	await _press_feed()
	if not _expect(hunter.health == 24 and not hunter.is_being_drained() and shade.size.y < first_height,
		"The cooldown blocks a second drain and its overlay animates"):
		return
	var remaining := player.feed_cooldown_remaining
	var exit: Area2D = current_scene.get_node("Exit")
	player.position = exit.global_position
	player.velocity = Vector2.ZERO
	await scene_changed
	player = current_scene.get_node("Vampire")
	var health_bar: ProgressBar = current_scene.get_node("HUD/Top/Health/Bar")
	if not _expect(current_scene.get("chapter") == 2 and player.health == 73 and health_bar.value == 73
		and absf(player.feed_cooldown_remaining - remaining) < 0.12, "The real exit carries HP and cooldown to the next floor"):
		return
	for enemy: Enemy in get_nodes_in_group(&"enemies"):
		enemy.passive = true
	await _frames(ceilf(remaining * 60.0) + 2)
	label = current_scene.get_node("HUD/Feed/Row/Seconds")
	if not _expect(player.feed_cooldown_remaining == 0.0 and label.text.is_empty(), "The cooldown runs out and the HUD returns to ready"):
		return
	knight = current_scene.get_node("Enemies/EntryKnight")
	knight.take_damage(53)
	player.health = 96
	player.position = knight.position - Vector2(32, 0)
	await _frames(2)
	await _press_feed()
	await _frames(31)
	if not _expect(knight.health == 0 and player.health == Player.MAX_HEALTH and health_bar.value == Player.MAX_HEALTH,
		"The ability can be used again on a knight and healing stops at maximum HP"):
		return
	print("Blood drain passed: thresholds, tutorial, range, interruption, healing, cooldown HUD and level transition.")
	quit(0)


func _press_feed() -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_RIGHT
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await physics_frame
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await physics_frame


func _frames(count: int) -> void:
	for _index in range(count):
		await physics_frame


func _expect(condition: bool, message: String) -> bool:
	if not condition:
		printerr("FAIL: ", message)
		quit(1)
	return condition
