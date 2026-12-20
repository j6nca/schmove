extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	for factor in [0.75,1.0,1.3]:
		var level = preload("res://scenes/undergrowth.tscn").instantiate()
		root.add_child(level)
		current_scene = level
		var p = level.player
		p.options = {}
		level.camera.zoom = Vector2.ONE * level.base_zoom * factor
		for i in 35:
			await physics_frame
		if "--capture" in OS.get_cmdline_user_args():
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("/private/tmp/garden-%d.png" % roundi(factor*100))
		for x in [80,190]:
			Input.action_press("move_right")
			for i in 90:
				if p.position.x >= x:
					break
				await physics_frame
			p.use_satchel(Vector2.DOWN)
			for i in 6:
				await physics_frame
			Input.action_release("move_right")
			p.use_satchel(Vector2.DOWN)
			for i in 44:
				await physics_frame
				var dist = (p.position - level.camera.position).abs() + Vector2(8,9)
				var half = Vector2(576,324) / level.camera.zoom
				if dist.x > half.x or dist.y > half.y:
					print("Offscreen ", factor, p.position)
					quit(2)
					return
			print(factor," landing ",p.position)
			if not p.is_on_floor() or (x == 80 and not level.BANKS[1].has_point(p.position + Vector2.DOWN*9)) or (x == 190 and not level.cleared):
				quit(3)
				return
		level.queue_free()
		await process_frame
	quit(0)
