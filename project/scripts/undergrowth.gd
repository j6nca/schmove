extends Node2D

@export_range(2.8, 4.0, 0.1) var base_zoom := 3.6
const ART = "res://assets/undergrowth/"
const CENTER = Vector2(160, 90)
const BANKS = [Rect2(0,129,104,112), Rect2(147,111,69,130), Rect2(255,88,65,153)]
const PLANTS = {
	"grass": [Vector2(3,129), Vector2(27,129), Vector2(151,111), Vector2(199,111), Vector2(307,88)],
	"flower": [Vector2(36,129), Vector2(190,111)],
	"sprout": [Vector2(45,129), Vector2(262,88)],
	"shroom": [Vector2(14,129), Vector2(294,88)]
}
@onready var player = $Player
@onready var camera = $Camera
var sky: Sprite2D
var meadow: Sprite2D
var blades: Sprite2D
var foreground: Sprite2D
var beetle: Sprite2D
var stems: Array[Sprite2D] = []
var elapsed := 0.0
var cleared := false
var message = Label.new()

func sprite(asset: String, pos: Vector2, depth: int) -> Sprite2D:
	var art = Sprite2D.new()
	art.texture = load(ART + asset + ".png")
	art.position = pos
	art.z_index = depth
	add_child(art)
	return art

func solid(rect: Rect2):
	var body = StaticBody2D.new()
	var hit = CollisionShape2D.new()
	hit.shape = RectangleShape2D.new()
	hit.shape.size = rect.size
	body.position = rect.get_center()
	body.add_child(hit)
	add_child(body)

func _ready():
	$Player/Camera2D.enabled = false
	camera.make_current()
	var settings = preload("res://scripts/view_settings.gd").new()
	add_child(settings)
	settings.setup(camera, base_zoom)
	sky = sprite("sky", CENTER, -6)
	meadow = sprite("meadow", CENTER, -5)
	blades = sprite("blades", CENTER, -4)
	sprite("banks", CENTER, -3)
	foreground = sprite("foreground", CENTER, 2)
	for bank in BANKS:
		solid(bank)
	for x in [-12,320]:
		solid(Rect2(x,-120,12,370))
	for kind in PLANTS:
		for pos in PLANTS[kind]:
			var plant = sprite(kind, pos, -2)
			plant.offset = Vector2(8,-8)
			if kind != "shroom":
				stems.append(plant)
	beetle = sprite("bug", Vector2(180,103), -1)
	settings.add_child(message)
	message.position = Vector2(32,24)
	message.add_theme_font_size_override("font_size",20)
	message.add_theme_color_override("font_color",Color("202037"))
	message.add_theme_color_override("font_outline_color",Color("c5e2b3"))
	message.add_theme_constant_override("outline_size",4)
	message.text = "The Undergrowth"

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		get_tree().reload_current_scene()

func _physics_process(delta):
	if player.position.y > 197:
		get_tree().reload_current_scene()
		return
	if not cleared and player.is_on_floor() and player.position.x >= 250:
		cleared = true
		message.text = "Crossing complete     ·     R to retry"
		message.modulate.a = 1
	elif not cleared:
		message.modulate.a = clampf(4 - elapsed, 0, 1)
	# Keep the whole crossing visible at default zoom, follow further when zoomed in.
	var follow = maxf(0, 160 - 576 / camera.zoom.x)
	var dx = clampf(player.position.x - 78, -70, 210)
	var target = CENTER + Vector2(dx * 0.10 + clampf(player.position.x - 160, -follow, follow), clampf((player.position.y - 121)*0.18,-18,9))
	camera.position = camera.position.lerp(target, 1-exp(-9*delta))
	var shift = camera.position - CENTER
	sky.position = CENTER + (shift * 0.93).round()
	meadow.position = CENTER + (shift * 0.65).round()
	foreground.position = Vector2(160 + round(shift.x * 0.32), round(camera.position.y + 324 / camera.zoom.y - 90))
	blades.position = CENTER + (shift * 0.32).round()

func _process(delta):
	elapsed += delta
	for i in stems.size():
		stems[i].skew = 0.08 * sin(elapsed * 1.7 + i)
	beetle.position.x = 180 + round(7 * sin(elapsed * 0.8))
	beetle.flip_h = cos(elapsed * 0.8) < 0
	queue_redraw()

func _draw():
	for i in 44:
		var pos = Vector2(fposmod(i*103 + elapsed*3,440)-60, fposmod(i*47 - elapsed*2,144)-16).round()
		draw_rect(Rect2(pos,Vector2.ONE),Color("fff5cc",0.65+0.3*sin(elapsed+i)))
