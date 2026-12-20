extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var level = preload("res://scenes/tutorial.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	for x in [-350,-32,270,980]:
		level.player.position = Vector2(x,{-350:321,-32:311,270:221,980:125}[x])
		level.camera.position = level.player.position+Vector2(60,-40)
		for i in 4:
			await physics_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/private/tmp/tutorial-%d.png" % x)
	for child in level.get_children():
		if child.has_method("toggle"):
			child.toggle()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/private/tmp/tutorial-options.png")
	quit()
