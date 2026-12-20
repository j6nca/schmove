extends SceneTree

func _initialize():
	check.call_deferred()

func check():
	var camera = Camera2D.new()
	root.add_child(camera)
	var menu = preload("res://scripts/view_settings.gd").new()
	root.add_child(menu)
	menu.save_path = "user://zoom-test.cfg"
	menu.setup(camera, 2.8)
	menu.toggle()
	menu.slider.value = 125
	if not paused or not camera.zoom.is_equal_approx(Vector2(3.5,3.5)):
		quit(1)
		return
	menu.toggle()
	var second = preload("res://scripts/view_settings.gd").new()
	root.add_child(second)
	second.save_path = menu.save_path
	second.setup(camera, 2.6)
	DirAccess.remove_absolute(menu.save_path)
	quit(0 if not paused and camera.zoom.is_equal_approx(Vector2(3.25,3.25)) else 2)
