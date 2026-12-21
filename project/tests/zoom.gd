extends SceneTree

func _initialize():
	check.call_deferred()

func check():
	var player = preload("res://scenes/player.tscn").instantiate()
	root.add_child(player)
	var camera = Camera2D.new()
	root.add_child(camera)
	var menu = preload("res://scripts/view_settings.gd").new()
	root.add_child(menu)
	menu.save_path = "user://zoom-test.cfg"
	var legacy = ConfigFile.new()
	legacy.set_value("movement","chain",true)
	legacy.set_value("movement","momentum",true)
	legacy.save(menu.save_path)
	menu.setup(camera, 2.8)
	if player.available() != 1 or not player.options.momentum:
		quit(3)
		return
	menu.set_option(true,"chain",player)
	if player.available() != 2:
		quit(4)
		return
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
	if player.available() != 1 or not player.options.momentum:
		quit(5)
		return
	print("One starting orb, temporary extra throw, other preferences preserved")
	quit(0 if not paused and camera.zoom.is_equal_approx(Vector2(3.25,3.25)) else 2)
