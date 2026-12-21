extends SceneTree

var level
var p
var failed := false

func _initialize():
	run.call_deferred()

func verify(ok, label):
	print(label, " ",p.position," grip ",p.grip_side," stamina ",p.stamina," orbs ",p.available())
	if not ok:
		failed = true
		push_error(label)

var held := {}

func hold(action):
	held[action] = true
	Input.action_press(action)

func release_key(action):
	held.erase(action)
	Input.action_release(action)

func tick(n):
	for i in n:
		# The desktop can clear simulated keys on window focus changes.
		for action in held:
			Input.action_press(action)
		await physics_frame

func shot(name):
	if "--capture" in OS.get_cmdline_user_args():
		RenderingServer.frame_post_draw.connect(save_frame.bind(name),CONNECT_ONE_SHOT)

func save_frame(name):
	root.get_texture().get_image().save_png(OS.get_environment("TMPDIR").path_join("wall-"+name+".png"))

func run():
	level = preload("res://scenes/wall_garden.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	p = level.hero
	p.options = {}
	await tick(40)
	verify(InputMap.action_get_events("grip")[0].physical_keycode == KEY_SHIFT,"Shift binding")
	shot("start")
	hold("move_right")
	await tick(43)
	p.jump_requested = true
	hold("grip")
	await tick(12)
	verify(p.grip_side == 1,"catch")
	hold("move_up")
	await tick(60)
	release_key("move_up")
	release_key("grip")
	verify(p.is_on_floor() and level.phase == 1,"crest")
	for i in 130:
		if p.position.x >= 343:
			break
		await physics_frame
	p.jump_requested = true
	hold("grip")
	await tick(12)
	release_key("move_right")
	hold("move_up")
	await tick(47)
	release_key("move_up")
	verify(p.grip_side == 1 and abs(p.position.y-170)<8,"reach mark")
	await tick(1)
	shot("kick")
	await tick(1)
	var before = p.stamina
	hold("move_left")
	p.jump_requested = true
	await tick(1)
	verify(p.velocity.x < 0 and p.stamina == before,"kick is free")
	release_key("grip")
	await tick(21)
	release_key("move_left")
	await tick(10)
	verify(level.phase == 2 and p.available() == 2,"training pair")
	shot("pair")
	await tick(2)
	p.use_satchel(Vector2.DOWN)
	hold("move_right")
	await tick(4)
	release_key("move_right")
	p.use_satchel(Vector2.DOWN)
	hold("grip")
	await tick(32)
	verify(p.grip_side == 1 and p.available() == 1,"catch without refill")
	shot("catch")
	p.use_satchel(Vector2(1,2))
	await tick(5)
	verify(p.live and p.live.stuck and p.available() == 0,"wall placement")
	shot("blast")
	p.use_satchel(Vector2.ZERO)
	release_key("grip")
	await tick(48)
	verify(level.phase == 3 and p.is_on_floor(),"upper bank")
	# Repeat on an empty tank, with no trial charge, to check grip independence.
	p.training_pair = false
	p.position = Vector2(349,151)
	p.launch(Vector2(110,0))
	hold("grip")
	await tick(12)
	verify(p.grip_side == 1 and p.available() == 0,"empty catch")
	before = p.stamina
	hold("move_down")
	await tick(8)
	release_key("move_down")
	verify(p.stamina == before,"free descent")
	p.jump_requested = true
	await tick(1)
	verify(abs(p.stamina - (before-35)) < 0.01 and p.velocity.y < 0,"climb hop")
	await tick(15)
	verify(p.grip_side == 1,"regrip")
	await tick(145)
	shot("low")
	await tick(45)
	verify(p.stamina == 0 and p.grip_side == 0 and p.velocity.y > 0 and p.velocity.y <= 70,"exhausted slide")
	release_key("grip")
	await tick(45)
	verify(p.stamina == 100 and p.available() == 1,"landing restores both")
	quit(1 if failed else 0)
