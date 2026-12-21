extends Node2D

# Each pip is one unspent throw.
@onready var hero = get_parent()
var clock_time := 0.0
const BAR_HEIGHT = 24
const BAR_OFFSET = 22
var bar_side := 0
var count := 0
var pop := 0.0
var far_side := Node2D.new()

func _ready():
	# Keep both passes above the terrain. The player sprite sits between them.
	hero.get_node("Sprite2D").z_index = 1
	z_index = 2
	far_side.z_index = -2
	add_child(far_side)
	far_side.draw.connect(draw_orbs.bind(far_side, false))

func _process(delta):
	clock_time += delta
	if hero.grip_side:
		bar_side = -hero.grip_side
	elif hero.stamina >= hero.MAX_STAMINA:
		bar_side = 0
	if hero.available() > count:
		pop = 0.24
	count = hero.available()
	pop = maxf(0,pop-delta)
	far_side.queue_redraw()
	queue_redraw()

func pixel(at: Vector2, size: Vector2, ink: Color):
	draw_rect(Rect2(at.round(),size),ink)

func draw_orbs(layer: Node2D, front: bool):
	var dark = Color("203647")
	var mint = Color("73f3c3") if front else Color("52bfaa")
	for i in count:
		var angle = clock_time * 2.3 + i * PI
		var depth = sin(angle)
		if (depth >= 0) != front:
			continue
		# Tilt the orbit so a sliver of the far orb peeks above the head.
		var x = cos(angle) * 13
		if hero.grip_side:
			x = x * 0.55 - hero.grip_side * 6
		var at = Vector2(x, -2 + depth * 6).round()
		var stretch = 1 if pop > 0.13 else 0
		layer.draw_rect(Rect2(at+Vector2(-2,-3),Vector2(5,7)),dark)
		layer.draw_rect(Rect2(at+Vector2(-3-stretch,-2),Vector2(7+2*stretch,5)),dark)
		layer.draw_rect(Rect2(at+Vector2(-2-stretch,-1),Vector2(5+2*stretch,3)),mint)
		layer.draw_rect(Rect2(at+Vector2(-1,-2),Vector2(3,5)),mint)
		layer.draw_rect(Rect2(at+Vector2(-1,-1),Vector2(2,1)),Color.WHITE)
		layer.draw_rect(Rect2(at+Vector2(0,2),Vector2(2,1)),Color("33b0a4"))

func draw_stamina():
	var fraction = clampf(hero.stamina / hero.MAX_STAMINA, 0, 1)
	var fill = BAR_HEIGHT * fraction
	var color = Color("73f3c3")
	if fraction < 0.2:
		color = Color("ff795e")
	elif hero.stamina < hero.CLIMB_COST:
		color = Color("ffca57")
	var bottom = Vector2(bar_side * BAR_OFFSET - 1, 10)
	pixel(bottom - Vector2(1,BAR_HEIGHT+1),Vector2(5,BAR_HEIGHT+2),Color("191b30"))
	pixel(bottom - Vector2(0,BAR_HEIGHT),Vector2(3,BAR_HEIGHT),Color("475061"))
	if fill > 0:
		draw_rect(Rect2(bottom - Vector2(0,fill),Vector2(3,fill)),color)
	# A small notch marks the cost of one climb jump.
	var mark = round(BAR_HEIGHT * hero.CLIMB_COST / hero.MAX_STAMINA)
	pixel(bottom + Vector2(-2 if bar_side < 0 else 3,-mark),Vector2(2,1),Color("fff5cc"))

func _draw():
	if bar_side:
		draw_stamina()
	draw_orbs(self, true)
