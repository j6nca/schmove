extends Node2D

# First climb, practice shaft, kick shelf, then launch back to the high gate.
const BANKS = [
	Rect2(-60,294,210,94), Rect2(150,238,210,110),
	Rect2(360,80,60,190),
	Rect2(215,178,109,20), Rect2(160,136,138,16)
]
const EXIT = Vector2(197,136)
@onready var hero = $Player
var camera = Camera2D.new()
var garden = preload("res://scripts/tutorial_garden.gd").new()
var hud = Label.new()
var phase := 0

func _ready():
	hero.force_walls = true
	$Player/Camera2D.enabled = false
	add_child(camera)
	camera.position = Vector2(150,235)
	var settings = preload("res://scripts/view_settings.gd").new()
	add_child(settings)
	settings.setup(camera, 3.0)
	add_child(garden)
	garden.setup(BANKS,Rect2(),EXIT)
	garden.follow(camera)
	for bank in BANKS:
		var body = StaticBody2D.new()
		var shape = CollisionShape2D.new()
		shape.shape = RectangleShape2D.new()
		shape.shape.size = bank.size
		body.position = bank.get_center()
		body.add_child(shape)
		add_child(body)
	var layer = CanvasLayer.new()
	add_child(layer)
	var ribbon = ColorRect.new()
	ribbon.size = Vector2(1152,94)
	ribbon.color = Color("202037dc")
	layer.add_child(ribbon)
	layer.add_child(hud)
	hud.position = Vector2(28,15)
	hud.add_theme_font_size_override("font_size",20)

func at_exit():
	return hero.is_on_floor() and hero.position.distance_to(EXIT - Vector2(0,8)) < 20

func _unhandled_input(event):
	if event.is_action_pressed("interact") and at_exit():
		get_tree().change_scene_to_file("res://scenes/rooftops.tscn")
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		get_tree().reload_current_scene()

func _physics_process(delta):
	var p = hero.position
	if p.y > 395:
		get_tree().reload_current_scene()
		return
	var target = Vector2(clampf(p.x+45,145,300),p.y-39)
	camera.position = camera.position.lerp(target,1-exp(-10*delta))
	garden.follow(camera)
	if hero.is_on_floor():
		hero.training_pair = false
		if abs(p.y-286)<1:
			phase = 0
		elif abs(p.y-230)<1:
			phase = 1
		elif abs(p.y-170)<1:
			phase = 2
			hero.training_pair = true
		elif abs(p.y-128)<1:
			phase = 3
	var heading = ["01    Grip","02    Kick away","03    Catch and launch","04    Garden gate"][phase]
	var hint = ""
	match phase:
		0:
			hint = "Jump into the step. Hold D to slide or Shift to grip. Climb with W / S."
			if hero.grip_side:
				hint = "Shift + W climbs. S descends free. Resting drains grip in 5s. Land to refill."
		1:
			hint = "Jump against the tall wall. Hold Shift + W to reach the gold mark."
			if hero.grip_side:
				hint = "Shift + Space hops up for 35 stamina. At gold, press A + Space to kick left for free."
		2:
			hint = "Two practice orbs! Throw down on gold. Step right, blast and hold Shift to catch."
			if hero.grip_side:
				hint = "Aim down-right into the wall. Click to stick slime, click again to launch left."
				if hero.live:
					hint = "Feet at or above the upper mark? Click to blast left."
			elif hero.live:
				hint = "Move a few pixels right. Click to launch, then hold Shift to catch the right wall."
		3:
			hint = "[E]   Enter Stage 01   /   Rooftops" if at_exit() else "Walk to the gold gate."
	if hero.grip_side and hero.stamina < 20:
		hint = "Red bar means low grip! Kick away with Space + A or descend with S."
	if hero.stamina <= 0:
		hint = "Grip exhausted. Kick away with Space or land to restore stamina and orbs."
	elif hero.grip_side and hero.available() == 0 and not hero.live:
		hint = "No orbs left. A wall catch keeps your stamina. Kick away or land to refill."
	hud.text = "WALL GARDEN     /     " + heading + "\n" + hint

func _draw():
	for y in [178,136]:
		draw_rect(Rect2(360,y-3,8,4),Color("ffca57"))
		draw_rect(Rect2(369,y-2,4,2),Color("ffca57"))
	draw_rect(Rect2(300,178,16,3),Color("ffca57"))
