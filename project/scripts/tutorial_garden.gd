extends Node2D

const ART = "res://assets/undergrowth/"
const SOIL = preload("res://assets/undergrowth/banks.png")
const INK = Color("202037")
const LIME = Color("bfdf59")
const GOLD = Color("ffca57")
var surfaces: Array
var vine: Rect2
var exit: Vector2
var sky: Sprite2D
var meadow: Sprite2D
var grass: Sprite2D
var plants: Array[Sprite2D] = []
var time := 0.0

func picture(asset: String, at: Vector2, depth: int) -> Sprite2D:
	var image = Sprite2D.new()
	image.texture = load(ART + asset + ".png")
	image.position = at
	image.z_index = depth
	add_child(image)
	return image

func setup(platforms: Array, stem: Rect2, door: Vector2):
	z_index = -2
	surfaces = platforms
	vine = stem
	exit = door
	sky = picture("sky",Vector2.ZERO,-4)
	meadow = picture("meadow",Vector2.ZERO,-3)
	grass = picture("blades",Vector2.ZERO,-2)
	for i in surfaces.size():
		var bank = surfaces[i]
		for x in range(10, int(bank.size.x)-48, 28):
			var kind = ["grass","flower","sprout","shroom","grass"][(i + x / 7) % 5]
			var sprig = picture(kind,bank.position + Vector2(x,0),1)
			sprig.offset = Vector2(8,-8)
			if kind != "shroom":
				plants.append(sprig)
	if vine.size == Vector2.ZERO:
		return
	for y in range(248,319,10):
		var left = y % 20 == 8
		var leaf = picture("sprout",Vector2(-10 + (-5 if left else 6),y-5),1)
		leaf.flip_h = left
	var bloom = picture("flower",Vector2(-1,230),1)
	bloom.scale = Vector2(2,2)
	picture("bug",Vector2(381,184),1)
	picture("bug",Vector2(701,156),1)

func follow(camera: Camera2D):
	# Keep art well beyond the viewport at the widest setting.
	var scale_factor = maxf(1.3, 3.9/camera.zoom.x)
	var center = camera.position.round()
	var progress = clampf((center.x+300)/1400,0,1)
	for layer in [sky,meadow,grass]:
		layer.scale = Vector2.ONE * scale_factor
	sky.position = center + Vector2(round((0.5-progress)*36),0)
	meadow.position = center + Vector2(round((0.5-progress)*82),0)
	grass.position = center + Vector2(round((0.5-progress)*136),0)

func _process(delta):
	time += delta
	for i in plants.size():
		plants[i].skew = sin(time*1.9+i)*0.07

func _draw():
	for i in surfaces.size():
		var rect = surfaces[i]
		# Reuse the moss, earth and dangling roots from the prototype bank.
		for x in range(0,int(rect.size.x),80):
			var width = minf(80,rect.size.x-x)
			var size = Vector2(width,minf(96,rect.size.y+2))
			draw_texture_rect_region(SOIL,Rect2(rect.position+Vector2(x,-2),size),Rect2(Vector2(96,187),size))
			for y in range(94,int(rect.size.y),72):
				size.y = minf(72,rect.size.y-y)
				draw_texture_rect_region(SOIL,Rect2(rect.position+Vector2(x,y),size),Rect2(Vector2(96,208),size))
		draw_rect(Rect2(rect.position+Vector2(0,rect.size.y-2),Vector2(rect.size.x,2)),INK)
		if vine.size != Vector2.ZERO and i in [3,4,5]:
			var start = rect.end.x-(47 if i == 3 else 28)
			draw_rect(Rect2(start,rect.position.y,26,3),GOLD)
			for x in [2,10,18]:
				draw_rect(Rect2(start+x,rect.position.y+3,4,2),Color("e88c49"))
	# Alternating leaves mark the full climbable height.
	if vine.size != Vector2.ZERO:
		var root = vine.get_center().x
		draw_rect(Rect2(root-4,vine.position.y-5,8,vine.size.y+5),INK)
		draw_rect(Rect2(root-3,vine.position.y-5,6,vine.size.y+5),Color("418150"))
		draw_rect(Rect2(root-2,vine.position.y-5,2,vine.size.y+5),LIME)
		for y in range(246,320,10):
			draw_rect(Rect2(root-5,y,10,2),Color("79b94c"))
		draw_rect(Rect2(root-7,238,17,3),LIME)
	# Rounded garden gate.
	for inset in [0,2,4]:
		var radius = 16-inset
		var c = [INK,GOLD,Color("493852")][inset/2]
		draw_circle(exit-Vector2(0,25),radius,c)
		draw_rect(Rect2(exit-Vector2(radius,25),Vector2(radius*2,25)),c)
	draw_string(ThemeDB.fallback_font,exit+Vector2(-6,-21),"→",HORIZONTAL_ALIGNMENT_LEFT,-1,16,GOLD)
