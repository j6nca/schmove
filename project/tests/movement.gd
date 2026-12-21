extends SceneTree

func _initialize():
	run.call_deferred()

func check(condition, label):
	if not condition:
		push_error(label)
		quit(1)
		return false
	print("PASS ",label)
	return true

func run():
	var level = preload("res://scenes/tutorial.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	var p = level.player
	p.options = {}
	p.position = Vector2(-254,321)
	for i in 5:
		await physics_frame
	Input.action_press("move_right")
	for i in 8:
		await physics_frame
	Input.action_release("move_right")
	if not check(not p.is_on_floor() and p.grace > 0,"walked off ledge"):
		return
	p.jump_requested = true
	await physics_frame
	if not check(p.velocity.y == -200,"coyote jump"):
		return
	p.options.variable = true
	await physics_frame
	if not check(p.velocity.y == -100,"short jump"):
		return
	p.options.variable = false
	p.position = Vector2(-320,318)
	p.velocity = Vector2.DOWN * 100
	p.jump_requested = true
	for i in 4:
		await physics_frame
	if not check(p.velocity.y < -150,"buffered jump"):
		return
	p.position = Vector2(-6,270)
	p.velocity = Vector2(100,140)
	p.options.wall = true
	Input.action_press("move_right")
	for i in 3:
		await physics_frame
	if not check(p.velocity.y == 70,"wall slide"):
		return
	p.jump_requested = true
	await physics_frame
	Input.action_release("move_right")
	if not check(p.velocity.x < 0 and p.velocity.y < 0,"wall jump"):
		return
	p.satchels_enabled = true
	p.position = Vector2(120,170)
	p.velocity = Vector2.RIGHT * 100
	var impulse = Vector2(200,-300)
	if not check(p.with_momentum(impulse) == impulse,"baseline launch"):
		return
	p.options.momentum = true
	if not check(p.with_momentum(impulse).x == 235,"momentum"):
		return
	p.launch(impulse)
	p.use_satchel(Vector2.DOWN)
	if not check(not p.live,"no chain by default"):
		return
	p.options.chain = true
	p.use_satchel(Vector2.DOWN)
	if not check(p.live and p.available() == 0,"extra throw"):
		return
	p.live.detonate()
	p.use_satchel(Vector2.DOWN)
	if not check(not p.live,"one extra throw only"):
		return
	quit(0)
