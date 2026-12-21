extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var level = preload("res://scenes/tutorial.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	var p = level.player
	p.position = Vector2(-10,312)
	p.options = {}
	for action in ["move_up","move_right","move_down","move_up"]:
		Input.action_press(action)
		for i in (7 if action == "move_right" else 80):
			var before = p.position
			await physics_frame
			if abs(p.position.x - before.x) > 1.77 or abs(p.position.y - before.y) > 1.5:
				push_error("Snap from %s to %s" % [before,p.position])
				quit(1)
				return
		Input.action_release(action)
		print(action,p.position)
		if action == "move_right" and not p.is_on_floor():
			quit(2)
			return
		if action == "move_down" and abs(p.position.y-312)>1:
			quit(3)
			return
	p.jump_requested = true
	Input.action_press("move_right")
	await physics_frame
	quit(0 if p.position.x < -8 and p.velocity.y < 0 and not p.climbing else 4)
