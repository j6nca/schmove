extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var level = preload("res://scenes/tutorial.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	var p = level.get_node("Player")
	p.options = {}
	for i in 5:
		await physics_frame
	Input.action_press("move_right")
	p.use_satchel(Vector2.DOWN)
	if p.live or p.satchels_enabled:
		quit(4)
		return
	for i in 55:
		await physics_frame
	p.jump_requested = true
	for i in 149:
		await physics_frame
	Input.action_release("move_right")
	for action in ["move_up", "move_down", "move_up"]:
		Input.action_press(action)
		for i in 68:
			await physics_frame
		Input.action_release(action)
		print(action, " ", p.position)
		var expected = 312 if action == "move_down" else 232
		if abs(p.position.y - expected) > 1 or p.satchels_enabled:
			quit(5)
			return
	Input.action_press("move_right")
	for i in 40:
		var previous = p.position
		await physics_frame
		if abs(p.position.x - previous.x) > p.SPEED / 60.0 + 0.1 or abs(p.position.y-232) > 0.2:
			push_error("Vine exit discontinuity %s -> %s" % [previous, p.position])
			quit(14)
			return
	print("Vine exit ", p.position)
	if not p.satchels_enabled:
		quit(6)
		return
	# After unlocking, walk against the cursor, then stop without turning.
	Input.action_release("move_right")
	for direction in ["move_left", "move_right"]:
		var left = direction == "move_left"
		# Headless Godot has a fixed pointer. Move the view underneath it.
		level.camera.offset.x += (120 if left else -120) - p.get_local_mouse_position().x
		level.camera.force_update_scroll()
		Input.action_press(direction)
		for i in 4:
			await physics_frame
		Input.action_release(direction)
		print(direction," ",p.get_node("Sprite2D").flip_h," ",p.get_local_mouse_position())
		if p.get_node("Sprite2D").flip_h != left or (p.get_local_mouse_position().x > 0) != left:
			push_error("Facing or opposing cursor failed for " + direction)
			quit(11)
			return
		await physics_frame
		if p.get_node("Sprite2D").flip_h != left:
			quit(12)
			return
	level.camera.offset = Vector2.ZERO
	print("Post-vine facing passed")
	Input.action_press("move_right")
	while p.position.x < 144:
		await physics_frame
	p.jump_requested = true
	for i in 32:
		await physics_frame
	Input.action_release("move_right")
	print("Jump ", p.position)
	for point in [291,486,758]:
		Input.action_press("move_right")
		for i in 140:
			if p.position.x >= point - (6 if point == 291 else 17):
				break
			await physics_frame
		p.use_satchel(Vector2.DOWN)
		while p.position.x < point:
			await physics_frame
		Input.action_release("move_right")
		print("Launch ", p.position, " ",p.live.impulse())
		p.use_satchel(Vector2.DOWN)
		for i in 42:
			await physics_frame
		print("Land ",p.position," lesson ",level.lesson)
		if not p.is_on_floor() or level.lesson != [291,486,758].find(point)+2:
			quit(2)
			return
	p.position = Vector2(323,260)
	p.velocity = Vector2.ZERO
	for i in 8:
		await physics_frame
	p.use_satchel(Vector2.DOWN)
	Input.action_press("move_left")
	for i in 4:
		await physics_frame
	p.use_satchel(Vector2.DOWN)
	for i in 48:
		await physics_frame
	print("Recovery ",p.position," lesson ",level.lesson)
	Input.action_release("move_left")
	if level.lesson != 1 or not p.is_on_floor():
		quit(3)
		return
	var key = InputEventKey.new()
	key.physical_keycode = KEY_E
	key.pressed = true
	level._unhandled_input(key)
	if current_scene != level:
		quit(7)
		return
	p.position = Vector2(982,125)
	for i in 5:
		await physics_frame
	level._unhandled_input(key)
	for i in 8:
		await physics_frame
	if current_scene.name != "WallGarden":
		quit(13)
		return
	current_scene.hero.position = Vector2(197,127)
	for i in 6:
		await physics_frame
	current_scene._unhandled_input(key)
	for i in 8:
		await physics_frame
	if current_scene.name != "Rooftops":
		quit(8)
		return
	p = current_scene.get_node("Player")
	p.options = {}
	for edge in [160,372,576]:
		Input.action_press("move_right")
		for i in 110:
			if p.position.x >= edge-21:
				break
			await physics_frame
		p.use_satchel(Vector2.DOWN)
		for i in 10:
			await physics_frame
		Input.action_release("move_right")
		p.use_satchel(Vector2.DOWN)
		for i in 42:
			await physics_frame
		print("Rooftops ",p.position)
		if not p.is_on_floor():
			quit(9)
			return
	Input.action_press("move_right")
	for i in 52:
		await physics_frame
	quit(0 if current_scene.cleared else 10)
