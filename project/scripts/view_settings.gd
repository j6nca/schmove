extends CanvasLayer

var save_path = "user://view.cfg"
var camera: Camera2D
var base: float
var panel = PanelContainer.new()
var slider = HSlider.new()
var readout = Label.new()
var config = ConfigFile.new()

func setup(stage_camera: Camera2D, stage_zoom: float):
	camera = stage_camera
	base = stage_zoom
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	var shortcut = Label.new()
	shortcut.text = "Esc   Settings"
	shortcut.position = Vector2(1014, 28)
	add_child(shortcut)
	add_child(panel)
	panel.position = Vector2(784, 48)
	panel.custom_minimum_size = Vector2(330, 0)
	var margin = MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	panel.add_child(margin)
	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	margin.add_child(box)
	var title = Label.new()
	title.text = "Settings"
	title.add_theme_font_size_override("font_size", 23)
	box.add_child(title)
	box.add_child(readout)
	slider.min_value = 75
	slider.max_value = 130
	slider.step = 5
	box.add_child(slider)
	var reset = Button.new()
	reset.text = "Use stage default"
	reset.pressed.connect(func(): slider.value = 100)
	box.add_child(reset)
	config.load(save_path)
	# Older builds persisted the temporary extra satchel across runs.
	if config.has_section_key("movement", "chain"):
		config.erase_section_key("movement", "chain")
	var player = get_parent().get_node_or_null("Player")
	if player:
		var switches = {"mute":"Mute sounds", "variable":"Variable jump height", "momentum":"Carry launch momentum", "chain":"Extra orb (this attempt)", "wall":"Wall grip and jumps"}
		if player.force_walls:
			switches.erase("wall")
			switches.erase("chain")
		for key in switches:
			var button = CheckBox.new()
			button.text = switches[key]
			button.button_pressed = config.get_value("movement",key,false)
			set_option(button.button_pressed,key,player)
			button.toggled.connect(set_option.bind(key,player))
			box.add_child(button)
	var close = Button.new()
	close.text = "Resume   [Esc]"
	close.pressed.connect(toggle)
	box.add_child(close)
	panel.hide()
	slider.value = config.get_value("camera", "percent", 100)
	slider.value_changed.connect(apply_zoom)
	apply_zoom(slider.value)

func set_option(enabled, key, player):
	if key != "chain":
		config.set_value("movement",key,enabled)
	player.options[key] = enabled
	if key == "mute":
		player.feedback.muted = enabled

func apply_zoom(percent: float):
	camera.zoom = Vector2.ONE * base * percent / 100.0
	camera.force_update_scroll()
	readout.text = "Zoom   %d%%     ·     Stage base   %.1f×" % [int(percent), base]

func toggle():
	panel.visible = not panel.visible
	get_tree().paused = panel.visible
	if panel.visible:
		slider.grab_focus()
	else:
		config.set_value("camera", "percent", slider.value)
		if config.save(save_path) != OK:
			push_warning("Could not save camera settings")

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		toggle()
