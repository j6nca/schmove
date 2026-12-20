extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	for frames in [8,12,15,20]:
		var level = preload("res://scenes/undergrowth.tscn").instantiate()
		root.add_child(level)
		current_scene = level
		var p = level.player
		p.options = {}
		p.position = Vector2(28,120)
		for i in 4:
			await physics_frame
		p.use_satchel(Vector2.DOWN)
		Input.action_press("move_right")
		for i in 9:
			await physics_frame
		p.jump_requested = true
		for i in frames:
			await physics_frame
		Input.action_release("move_right")
		var satchel = p.live
		var valid = satchel.reachable()
		print("Frame ",frames," body distance ",satchel.body_distance()," valid ",valid)
		var expected = frames < 20
		p.throw_requested = true
		await physics_frame
		if valid != expected or p.boosted != expected or (expected and p.velocity != Vector2(285,-310)):
			quit(1)
			return
		level.queue_free()
		await process_frame
	var scene = preload("res://scenes/tutorial.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	var player = scene.player
	player.position = Vector2(319,205)
	player.satchels_enabled = true
	await physics_frame
	player.use_satchel(Vector2.DOWN)
	var charge = player.live
	charge.stuck = true
	charge.position = Vector2(320,210)
	await physics_frame
	if not charge.reachable():
		quit(2)
		return
	# Move the charge above the solid lip while the grace timer is live.
	charge.position = Vector2(338,187)
	if charge.reachable():
		quit(3)
		return
	print("Solid ledge blocks blast")
	player.set_physics_process(false)
	charge.position = player.position + Vector2.UP * 44
	if not charge.reachable():
		quit(4)
		return
	for i in 5:
		await physics_frame
	if charge.reachable():
		quit(5)
		return
	print("Grace expires even at a fixed distance")
	quit(0)
