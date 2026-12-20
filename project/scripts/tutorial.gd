extends Node2D

@export_range(1.5, 4.0, 0.1) var base_zoom := 2.8

# Top surfaces, in traversal order. The lower shelf catches missed crossings.
const APPROACH = [Rect2(-390,330,140,70), Rect2(-226,320,226,80)]
const VINE = Rect2(-24,240,28,80)
const LEDGES = [
	Rect2(0,240,150,90), Rect2(178,230,132,50),
	Rect2(332,192,158,44), Rect2(605,164,157,50),
	Rect2(880,134,170,70), Rect2(310,270,740,50)
]
const LESSONS = [
	["Satchels unlocked", "Left click to throw. Click again to blast. Jump across to the gold strip."],
	["Lift off", "Click straight down on gold. Step right a little, then click again."],
	["Cross the gap", "Throw straight down. Walk right until the dots arc across, then click."],
	["Commit", "Launch from the lip. Get a full diagonal arc before you detonate."],
	["Summit", "Walk to the gold doorway to enter the first stage."],
	["Recovery", "Stop just short of the left wall. Throw down, hold A and blast up."]
]
@onready var player = $Player
var camera = Camera2D.new()
var hud = Label.new()
var lesson := 0
var garden = preload("res://scripts/tutorial_garden.gd").new()
const EXIT = Vector2(982,134)

func at_exit() -> bool:
	return player.is_on_floor() and abs(player.position.x - EXIT.x) <= 20 and abs(player.position.y + 8 - EXIT.y) < 1

func _ready():
	$Player/Camera2D.enabled = false
	add_child(camera)
	var settings = preload("res://scripts/view_settings.gd").new()
	add_child(settings)
	settings.setup(camera, base_zoom)
	camera.position = player.position + Vector2(60,-40)
	player.satchels_enabled = false
	player.ladder = VINE
	add_child(garden)
	garden.setup(APPROACH + LEDGES, VINE, EXIT)
	garden.follow(camera)
	var layer = CanvasLayer.new()
	add_child(layer)
	var ribbon = ColorRect.new()
	ribbon.color = Color("202037dc")
	ribbon.size = Vector2(1152,94)
	layer.add_child(ribbon)
	layer.add_child(hud)
	hud.position = Vector2(32,16)
	hud.add_theme_font_size_override("font_size", 21)
	hud.add_theme_color_override("font_color", Color("e5fff5"))
	for rect in APPROACH + LEDGES:
		var body = StaticBody2D.new()
		var hit = CollisionShape2D.new()
		hit.shape = RectangleShape2D.new()
		hit.shape.size = rect.size
		body.position = rect.get_center()
		body.add_child(hit)
		add_child(body)

func _unhandled_input(event):
	if event.is_action_pressed("interact") and at_exit():
		get_tree().change_scene_to_file("res://scenes/rooftops.tscn")
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		get_tree().reload_current_scene()

func _physics_process(delta):
	var p = player.position
	if p.y > 440:
		if player.satchels_enabled:
			player.position = Vector2(46,231)
			player.velocity = Vector2.ZERO
			player.boosted = false
			if player.live:
				player.live.queue_free()
				player.live = null
			return
		get_tree().reload_current_scene()
		return
	if p.x >= 28 and player.is_on_floor():
		player.satchels_enabled = true
	if player.is_on_floor() and not player.climbing:
		for i in LEDGES.size():
			var rect = LEDGES[i]
			if abs(p.y + 8 - rect.position.y) < 1 and p.x >= rect.position.x-5 and p.x <= rect.end.x+5:
				lesson = i

	var target = p + Vector2(60,-40)
	camera.position = camera.position.lerp(target, 1-exp(-9*delta))
	camera.position.y = maxf(camera.position.y, p.y - 240.0 / camera.zoom.y)
	garden.follow(camera)
	if not player.satchels_enabled or p.x < 0 or player.climbing:
		var hint = "A / D to move. Press Space as you reach the gap."
		if p.x > -230:
			hint = "Stand by the flowering vine. Hold W to climb up or S to climb down."
		if p.y <= 232.1 and p.x > -30:
			hint = "Press D to step onto the ledge. Use S at the vine to climb back down."
		hud.text = "SCHMOVE     /     Movement" + "\n" + hint
		return
	if at_exit():
		hud.text = "TUTORIAL COMPLETE\n[E]   Enter Stage 01   /   Rooftops"
		return
	var heading = "SCHMOVE     /     %s     %s" % [("0"+str(lesson+1)) if lesson < 5 else "↩", LESSONS[lesson][0]]
	var state = "READY"
	if player.live:
		state = ("CLICK TO BLAST" if player.live.reachable() else "OUT OF REACH") + "   %.1fs" % player.live.fuse
	elif player.boosted:
		state = "AIR THROW READY" if player.can_chain() else "LAND TO REARM"
	hud.text = heading + "          ·          " + state + "\n" + LESSONS[lesson][1]
