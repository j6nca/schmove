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
var used := 0
var training_pair := false
var grip_side := 0
const MAX_STAMINA = 100.0
var stamina := MAX_STAMINA
var grip_lock := 0.0
var force_walls := false
const CLIMB_COST = 35.0
const CLIMB_SPEED = 60.0
var wall_lock := 0.0
var squash := 0.0
var vine_lock := 0.0
var stepping_off := false

func _ready():
	add_child(feedback)
	add_child(preload("res://scripts/slime_orbit.gd").new())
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
	elif available() > 0:
		used += 1
		feedback.emit("throw", global_position)
		live = SATCHEL.instantiate()
		live.player = self
		get_parent().add_child(live)
		live.global_position = global_position
		live.velocity = direction.normalized() * 180.0
		live.throw_wall = grip_side

func available() -> int:
	if not satchels_enabled:
		return 0
	var capacity = 2 if training_pair or options.get("chain", false) else 1
	return maxi(0, capacity - used)

func refill():
	used = 1 if live else 0
	stamina = MAX_STAMINA
	grip_side = 0
	boosted = false
	jumping = false

func with_momentum(impulse: Vector2) -> Vector2:
	if options.get("momentum", false) and impulse.x * velocity.x > 0:
		impulse.x = clampf(impulse.x + velocity.x * 0.35, -360, 360)
	return impulse

func launch(impulse: Vector2):
	used = maxi(used, 1)
	grip_side = 0
	grip_lock = 0.1
	grace = 0
	buffer = 0
	jumping = false
	wall_lock = 0
	squash = -0.13
	velocity = impulse
	boosted = true

func climb(delta: float, horizontal: float) -> bool:
	var vertical = Input.get_axis("move_up", "move_down")
	var top = ladder.position.y - 8 - safe_margin * 2
	var center = ladder.get_center().x
	if climbing and horizontal > 0 and position.y <= top:
		stepping_off = true
	if jump_requested or horizontal < 0 or vertical > 0:
		stepping_off = false
	if stepping_off:
		# Stay supported across the gap until our feet overlap the ledge.
		$Sprite2D.flip_h = false
		$AnimationTree["parameters/conditions/idle"] = false
		$AnimationTree["parameters/conditions/walk"] = true
		move_and_collide(Vector2(SPEED * delta, 0))
		if not test_move(global_transform, Vector2.DOWN):
			return true
		stepping_off = false
		climbing = false
		vine_lock = 0.18
		return true
	if climbing and (jump_requested or (horizontal != 0 and (vertical == 0 or position.y <= top))):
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
	velocity = Vector2.ZERO
	position.x = move_toward(position.x, center, SPEED * delta)
	# Clear the platform edge before descending from above.
	if position.x <= center or vertical < 0:
		position.y = clampf(position.y + vertical * 80 * delta, top, ladder.end.y - 8)
	if position.y >= ladder.end.y - 8:
		climbing = false
	$AnimationTree["parameters/conditions/idle"] = vertical == 0
	$AnimationTree["parameters/conditions/walk"] = vertical != 0
	return true

func wall_contact() -> int:
	if not force_walls and not options.get("wall", false):
		return 0
	if grip_side and test_move(global_transform, Vector2(grip_side,0)):
		return grip_side
	if is_on_wall():
		return int(-sign(get_wall_normal().x))
	if Input.is_action_pressed("grip"):
		for side in [-1,1]:
			if test_move(global_transform, Vector2(side,0)):
				return side
	return 0

func wall_motion(side: int, horizontal: float, delta: float):
	var vertical = Input.get_axis("move_up","move_down")
	var grab = Input.is_action_pressed("grip") and stamina > 0 and grip_lock <= 0
	grip_side = 0
	if buffer > 0 and wall_lock <= 0 and not (grace > 0 and not boosted):
		var upward = grab and horizontal*side >= 0
		if not upward or stamina >= CLIMB_COST:
			if upward:
				stamina -= CLIMB_COST
			velocity = Vector2(0 if upward else -side*155, -200)
			wall_lock = 0.14
			grip_lock = 0.2
			buffer = 0
			grace = 0
			boosted = false
			jumping = true
			squash = -0.1
			$Sprite2D.flip_h = (side if upward else -side) < 0
			feedback.emit("jump",global_position)
			return
	if grab:
		grip_side = side
		boosted = false
		grace = 0
		jumping = false
		$Sprite2D.flip_h = side < 0
		velocity = Vector2(side*10, vertical*CLIMB_SPEED)
		var drain = MAX_STAMINA/1.5 if vertical < 0 else (20.0 if vertical == 0 else 0.0)
		stamina = maxf(0,stamina-drain*delta)
		if stamina < 0.001:
			stamina = 0
			grip_side = 0
	elif horizontal*side > 0 or (stamina <= 0 and Input.is_action_pressed("grip")):
		if stamina <= 0 and Input.is_action_pressed("grip"):
			velocity.x = side * 10
		velocity.y = minf(velocity.y,70)

func _physics_process(delta):
	grip_lock = maxf(0,grip_lock-delta)
	vine_lock = maxf(0, vine_lock-delta)
	squash = move_toward(squash, 0, delta*1.6)
	$Sprite2D.scale = Vector2(1+squash,1-squash)
	$Sprite2D.position.y = 8*squash
	var input = Input.get_axis("move_left", "move_right")
	var was_grounded = is_on_floor() and not climbing
	if climb(delta, input):
		grip_side = 0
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
	var side = 0 if was_grounded else wall_contact()
	if side:
		wall_motion(side,input,delta)
	elif grip_side:
		# Carry the last few pixels over the lip when climbing up.
		if Input.is_action_pressed("move_up") and Input.is_action_pressed("grip"):
			velocity = Vector2(grip_side*90,-45)
			wall_lock = 0.09
		grip_side = 0
	if buffer > 0 and grace > 0 and not boosted:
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
		refill()
	var walking = abs(velocity.y) > 1 if grip_side else abs(velocity.x) > 1
	$AnimationTree["parameters/conditions/idle"] = not walking
	$AnimationTree["parameters/conditions/walk"] = walking
