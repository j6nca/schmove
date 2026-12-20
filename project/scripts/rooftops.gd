extends Node2D

@export_range(1.5, 4.0, 0.1) var base_zoom := 2.6

const ROOFS = [
	Rect2(0,240,160,180), Rect2(268,214,104,206),
	Rect2(490,186,86,234), Rect2(698,156,145,264)
]
@onready var player = $Player
var hud = Label.new()
var cleared := false

func _ready():
	var camera = $Player/Camera2D
	var settings = preload("res://scripts/view_settings.gd").new()
	add_child(settings)
	settings.setup(camera, base_zoom)
	camera.offset = Vector2(60,-40)
	camera.limit_left = -40
	camera.limit_right = 920
	camera.limit_bottom = 378
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.position = Vector2(40,26)
	hud.add_theme_font_size_override("font_size",22)
	hud.text = "01    /    ROOFTOPS"
	for roof in ROOFS:
		var body = StaticBody2D.new()
		var hit = CollisionShape2D.new()
		hit.shape = RectangleShape2D.new()
		hit.shape.size = roof.size
		body.position = roof.get_center()
		body.add_child(hit)
		add_child(body)

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		get_tree().reload_current_scene()

func _physics_process(_delta):
	if player.position.y > 395:
		get_tree().reload_current_scene()
	elif not cleared and player.is_on_floor() and player.position.x >= 780:
		cleared = true
		hud.text = "ROOFTOPS COMPLETE     /     R to retry"

func _draw():
	draw_rect(Rect2(-500,-500,2000,1000),Color("281e3e"))
	draw_circle(Vector2(643,92),44,Color("ff926d"))
	for i in range(-1,18):
		var y = 135 + (i*47)%93
		draw_rect(Rect2(i*56,y,55,360),Color("483052"))
	for roof in ROOFS:
		draw_rect(roof,Color("171932"))
		draw_rect(Rect2(roof.position,Vector2(roof.size.x,4)),Color("79efcf"))
		for x in range(12,int(roof.size.x)-10,18):
			for y in range(20,160,27):
				draw_rect(Rect2(roof.position+Vector2(x,y),Vector2(7,12)),Color("605272"))
	draw_line(Vector2(780,156),Vector2(780,112),Color.WHITE,2)
	draw_colored_polygon(PackedVector2Array([Vector2(780,112),Vector2(806,120),Vector2(780,128)]),Color("ffcb75"))
