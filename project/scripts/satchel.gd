extends CharacterBody2D

const RADIUS = 36.0
const AIR_GRACE = 4.0 / 60.0
const MAX_OVERSHOOT = 8.0
var grace_left := 0.0
var player
var throw_wall := 0
var stuck := false
var spent := false
var fuse := 3.0

func _ready():
	collision_layer = 4
	collision_mask = 1
	$AnimationPlayer.play("idle")

func _physics_process(delta):
	if not stuck:
		velocity.y += 380 * delta
		stuck = move_and_collide(velocity * delta) != null
	# Only a clear, overlapping blast can start the brief late-input window.
	if not clear_path():
		grace_left = 0
	elif body_distance() <= RADIUS:
		grace_left = AIR_GRACE
	else:
		grace_left = maxf(0, grace_left - delta)
	fuse -= delta
	queue_redraw()
	if fuse <= 0:
		detonate()

func body_distance() -> float:
	var collider: CollisionShape2D = player.get_node("CollisionShape2D")
	var half_size: Vector2 = collider.shape.size * 0.5
	var local = collider.to_local(global_position)
	var nearest = collider.to_global(local.clamp(-half_size, half_size))
	return global_position.distance_to(nearest)

func clear_path() -> bool:
	var ray = PhysicsRayQueryParameters2D.create(global_position, player.global_position, 1)
	return get_world_2d().direct_space_state.intersect_ray(ray).is_empty()

func reachable() -> bool:
	var distance = body_distance()
	var late = not player.is_on_floor() and grace_left > 0.00001 and distance <= RADIUS + MAX_OVERSHOOT
	return (distance <= RADIUS or late) and clear_path()

func impulse() -> Vector2:
	var offset = player.global_position - global_position
	# Smooth out tiny aiming errors when throwing straight down.
	var side = clampf(offset.x / 16.0, -1, 1)
	# A throw into the wall starts just two pixels from the hand. Give it
	# enough outward push to clear the wall, including in the preview.
	if throw_wall and stuck and player.grip_side == throw_wall and offset.y < 0 and offset.x*throw_wall < 0:
		side = -throw_wall * 0.58
	if offset.y < 0:
		return player.with_momentum(Vector2(285 * side, -345 + 35 * abs(side)))
	return player.with_momentum(offset.normalized() * 310)

func _draw():
	if spent:
		return
	var valid = reachable()
	var ink = Color("70ffce") if valid else Color("ff826b")
	draw_arc(Vector2.ZERO, RADIUS, 0, TAU, 64, Color(ink, 0.6), 0.8)
	draw_arc(Vector2.ZERO, 9, -PI/2, TAU * fuse/3 - PI/2, 40, ink, 1)
	if valid:
		var start = player.global_position - global_position
		for i in range(1, 8):
			var t = i * 0.05
			draw_circle(start + impulse() * t + Vector2.DOWN * 490 * t*t, 1.2, ink)

func detonate():
	if spent:
		return
	spent = true
	set_physics_process(false)
	queue_redraw()
	player.live = null
	player.feedback.emit("blast",global_position)
	if reachable():
		player.launch(impulse())
	$AnimationPlayer.play("explosion")
	await $AnimationPlayer.animation_finished
	queue_free()
