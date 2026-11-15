extends SceneTree

const LEVELS := ["01_basement", "02_guard_wing", "03_grand_gallery", "04_upper_tower", "05_throne_room"]
const COUNTS := [7, 9, 9, 9, 10]
const Player := preload("res://scripts/player.gd")
const Enemy := preload("res://scripts/melee_enemy.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for index in range(LEVELS.size()):
		if not await _load(index) or not await _check_patrols(COUNTS[index]):
			return
	if not await _check_jump(0, "CellHuntress", Vector2(211, 960), Vector2(337, 916)):
		return
	if not await _check_jump(2, "FirstBalconyKnight", Vector2(1254, 394), Vector2(1410, 386)):
		return
	if not await _check_knight():
		return
	if not await _load(0):
		return
	var player: Player = current_scene.get_node("Vampire")
	var hunter: Enemy = current_scene.get_node("Enemies/PassageHuntress")
	var start := hunter.position.x
	player.position = hunter.position + Vector2(-96, 0)
	var sprite: Sprite2D = hunter.get_node("Sprite")
	var winding_up := func() -> bool: return sprite.texture.resource_path.ends_with("/attack.png")
	if not _expect(await _until(winding_up, 95) and hunter.position.x < start and player.health == 100,
		"The huntress approaches and winds up before dealing damage"):
		return
	player.position = hunter.position + Vector2(35, 0)
	await _frames(32)
	if not _expect(player.health == 100, "Moving behind the windup avoids the attack"):
		return
	if not _expect(await _until(func() -> bool: return player.health < 100, 95),
		"The next swing can hit the vampire"):
		return
	var bar: ProgressBar = current_scene.get_node("HUD/Top/Health/Bar")
	if not _expect(player.health == 85 and bar.value == 85, "One spear hit deals 15 damage and updates HP"):
		return
	await _frames(2)
	if not _expect(player.sprite.rotation > 0.07, "The vampire recoils away from the spear"):
		return

	player.position = hunter.position + Vector2(-35, 0)
	_click(true)
	await _frames(14)
	_click(false)
	if not _expect(hunter.health == 25 and absf(sprite.rotation) > 0.07 and sprite.texture.resource_path.ends_with("/hurt.png"),
		"The vampire's sword damages and interrupts the huntress"):
		return
	await _frames(9)
	_click(true)
	await _frames(14)
	_click(false)
	if not _expect(hunter.health == 0 and hunter.collision_layer == 0 and sprite.texture.resource_path.ends_with("/death.png"),
		"The second sword hit defeats the huntress and disables her hitbox"):
		return

	if not await _load(0):
		return
	var original_id := current_scene.get_instance_id()
	player = current_scene.get_node("Vampire")
	hunter = current_scene.get_node("Enemies/PassageHuntress")
	player.position = hunter.position + Vector2(-35, 0)
	if not _expect(await _until(func() -> bool: return player.health == 0, 545), "Repeated hits reduce HP to zero"):
		return
	await _frames(8)
	if not _expect(current_scene.get_instance_id() == original_id and player.sprite.frame >= 28,
		"The vampire plays a defeat pose before the level reloads"):
		return
	var reloaded := func() -> bool: return current_scene != null and current_scene.get_instance_id() != original_id
	if not _expect(await _until(reloaded, 45), "The floor reloads when the defeat animation finishes"):
		return
	player = current_scene.get_node("Vampire")
	bar = current_scene.get_node("HUD/Top/Health/Bar")
	if not _expect(current_scene.get("chapter") == 1 and player.health == 100 and bar.value == 100,
		"The same floor restarts with full HP"):
		return
	print("Combat passed: 44 placements, patrols, pursuit up a step and over a gap, damage and restart.")
	quit(0)


func _check_jump(level_index: int, enemy_name: String, start: Vector2, destination: Vector2) -> bool:
	if not await _load(level_index):
		return false
	var player: Player = current_scene.get_node("Vampire")
	var enemy: Enemy = current_scene.get_node("Enemies/" + enemy_name)
	player.position = destination
	enemy.position = start
	for other: Enemy in current_scene.get_node("Enemies").get_children():
		if other != enemy:
			other.set_physics_process(false)
	var rising := func() -> bool: return enemy.velocity.y < -150.0
	if not _expect(await _until(rising, 130) and player.health == 100,
		"%s notices the player across terrain and takes off" % enemy_name):
		return false
	var landed := func() -> bool:
		return enemy.is_on_floor() and absf(enemy.position.y - destination.y) < 1.0 and absf(enemy.position.x - destination.x) < 75.0
	if not _expect(await _until(landed, 100), "%s lands on the intended platform at %s" % [enemy_name, enemy.position]):
		return false
	return _expect(await _until(func() -> bool: return player.health < 100, 110),
		"%s can resume the fight after landing" % enemy_name)


func _check_knight() -> bool:
	if not await _load(1):
		return false
	var knight: Enemy = current_scene.get_node("Enemies/BridgeKnight")
	var player: Player = current_scene.get_node("Vampire")
	player.position = knight.position + Vector2(-44, 0)
	var sword := knight.get_node("Sprite") as Sprite2D
	var winding_up := func() -> bool: return sword.texture == knight.attack_texture
	if not _expect(knight.health == 75 and await _until(winding_up, 25), "Knight readies his own sword animation"):
		return false
	player.position = knight.position + Vector2(43, 0)
	await _frames(22)
	if not _expect(player.health == 100, "Moving behind the knight during windup avoids his swing"):
		return false
	if not _expect(await _until(func() -> bool: return player.health < 100, 128)
		and player.health == 75 and sword.frame == 2, "The knight deals 25 HP on the contact frame"):
		return false
	player.position = knight.position + Vector2(-38, 0)
	for remaining in [50, 25, 0]:
		_click(true)
		await _frames(14)
		_click(false)
		if not _expect(knight.health == remaining, "The sword reduces knight HP to %d" % remaining):
			return false
		await _frames(9)
	await _frames(48)
	return _expect(not is_instance_valid(knight), "The defeated knight fades out")


func _check_patrols(count: int) -> bool:
	var player := current_scene.get_node("Vampire") as CharacterBody2D
	player.set_physics_process(false)
	var enemies := current_scene.get_node("Enemies").get_children()
	if not _expect(enemies.size() == count, "Expected enemy count on %s" % current_scene.name):
		return false
	var starts: Array[Vector2] = []
	for hunter: Enemy in enemies:
		starts.append(hunter.position)
	await _frames(160)
	for index in range(enemies.size()):
		var hunter: Enemy = enemies[index]
		var traveled := absf(hunter.position.x - starts[index].x)
		if not _expect(traveled > 1.0 and traveled <= hunter.patrol_radius + 0.1
			and hunter.is_on_floor(), "%s patrols the platform" % hunter.name):
			return false
	return true


func _load(index: int) -> bool:
	var path := "res://scenes/levels/%s.tscn" % LEVELS[index]
	if not _expect(change_scene_to_file(path) == OK, "Load %s" % LEVELS[index]):
		return false
	await scene_changed
	return true


func _click(pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	Input.parse_input_event(event)


func _until(condition: Callable, limit: int) -> bool:
	for _frame in range(limit):
		await physics_frame
		if condition.call():
			return true
	return false


func _frames(count: int) -> void:
	for _frame in range(count):
		await physics_frame


func _expect(condition: bool, message: String) -> bool:
	if not condition:
		printerr("FAIL: ", message)
		quit(1)
	return condition
