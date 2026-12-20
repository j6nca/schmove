extends CharacterBody2D

const SATCHEL = preload("res://scenes/satchel.tscn")
const SPEED = 100.0
const GRAVITY = 980.0
var satchels_enabled := true
var ladder := Rect2()
var climbing := false
var live: CharacterBody2D
var boosted := false
var throw_requested := false
var jump_requested := false

var feedback = preload("res://scripts/feedback.gd").new()
var options := {}
var grace := 0.0
var buffer := 0.0
var jumping := false
var chained := false
var wall_lock := 0.0
var squash := 0.0
var vine_lock := 0.0

func _ready():
	add_child(feedback)
	collision_layer = 2
	collision_mask = 1
	$Sprite2D.material = ShaderMaterial.new()
	$Sprite2D.material.shader = preload("res://assets/shaders/entity.gdshader")
	$Sprite2D.material.set_shader_parameter("color", Color("222135"))

func _unhandled_input(event):
	if satchels_enabled and event.is_action_pressed("throw"):
		throw_requested = true
	if event.is_action_pressed("ui_accept"):
		jump_requested = true

func use_satchel(direction: Vector2):
	if not satchels_enabled or climbing:
		return
	if live:
		live.detonate()
	elif not boosted or can_chain():
		if boosted:
			chained = true
		feedback.emit("throw", global_position)
		live = SATCHEL.instantiate()
		live.player = self
		get_parent().add_child(live)
		live.global_position = global_position
		live.velocity = direction.normalized() * 180.0

func can_chain() -> bool:
	return boosted and options.get("chain", false) and not chained

func with_momentum(impulse: Vector2) -> Vector2:
	if options.get("momentum", false) and impulse.x * velocity.x > 0:
		impulse.x = clampf(impulse.x + velocity.x * 0.35, -360, 360)
	return impulse

func launch(impulse: Vector2):
	grace = 0
	buffer = 0
	jumping = false
	wall_lock = 0
	squash = -0.13
	velocity = impulse
	boosted = true

func climb(delta: float, horizontal: float) -> bool:
	var vertical = Input.get_axis("move_up", "move_down")
	if climbing and (jump_requested or (horizontal != 0 and (vertical == 0 or position.y <= ladder.position.y - 7.9))):
		if horizontal > 0 and position.y <= ladder.position.y - 7.9:
			position.x = ladder.end.x
		climbing = false
		vine_lock = 0.18
		jumping = jump_requested
		if jumping:
			feedback.emit("jump",global_position + Vector2.DOWN*7)
		velocity.y = -200 if jump_requested else 0
		jump_requested = false
		return false
	if not climbing:
		if vine_lock > 0 or ladder.size == Vector2.ZERO or vertical == 0 or boosted or live:
			return false
		var feet = position.y + 8
		if abs(position.x - ladder.get_center().x) > ladder.size.x / 2:
			return false
		if feet < ladder.position.y - 1 or feet > ladder.end.y + 1:
			return false
		if vertical > 0 and feet >= ladder.end.y - 1:
			return false
		if vertical < 0 and feet <= ladder.position.y + 0.1 and (is_on_floor() or horizontal != 0):
			return false
		climbing = true
		position.x = ladder.get_center().x
	velocity = Vector2.ZERO
	position.y = clampf(position.y + vertical * 80 * delta, ladder.position.y - 8, ladder.end.y - 8)
	if position.y >= ladder.end.y - 8:
		climbing = false
	$AnimationTree["parameters/conditions/idle"] = vertical == 0
	$AnimationTree["parameters/conditions/walk"] = vertical != 0
	return true

func _physics_process(delta):
	vine_lock = maxf(0, vine_lock-delta)
	squash = move_toward(squash, 0, delta*1.6)
	$Sprite2D.scale = Vector2(1+squash,1-squash)
	$Sprite2D.position.y = 8*squash
	var input = Input.get_axis("move_left", "move_right")
	var was_grounded = is_on_floor() and not climbing
	if climb(delta, input):
		buffer = 0
		grace = 0
		jumping = false
		throw_requested = false
		jump_requested = false
		return
	# Keep facing independent of mouse aim and squash animation.
	if input != 0:
		$Sprite2D.flip_h = input < 0
	grace = 0.09 if was_grounded else maxf(0, grace-delta)
	buffer = 0.1 if jump_requested else maxf(0, buffer-delta)
	wall_lock = maxf(0,wall_lock-delta)
	if boosted:
		velocity.x = move_toward(velocity.x, input * SPEED, 90 * delta)
	elif wall_lock <= 0:
		velocity.x = input * SPEED
	velocity.y += GRAVITY * delta
	var wall = options.get("wall", false) and is_on_wall() and not was_grounded and not climbing and not boosted
	if wall and input * get_wall_normal().x < 0:
		velocity.y = minf(velocity.y,70)
	if buffer > 0 and (grace > 0 or wall) and not boosted:
		if wall and grace <= 0:
			velocity.x = get_wall_normal().x * 155
			wall_lock = 0.14
		velocity.y = -200
		jumping = true
		grace = 0
		buffer = 0
		squash = -0.10
		feedback.emit("jump",global_position + Vector2.DOWN*7)
	elif jumping and options.get("variable",false) and not Input.is_action_pressed("ui_accept"):
		velocity.y = maxf(velocity.y,-100)
		jumping = false
	if throw_requested:
		use_satchel(get_local_mouse_position())
	throw_requested = false
	jump_requested = false
	var fall_speed = velocity.y
	move_and_slide()
	if is_on_floor():
		if not was_grounded and fall_speed > 100:
			squash = 0.16
			feedback.emit("land",global_position + Vector2.DOWN*7)
		boosted = false
		jumping = false
		chained = false
	var walking = abs(velocity.x) > 1
	$AnimationTree["parameters/conditions/idle"] = not walking
	$AnimationTree["parameters/conditions/walk"] = walking
