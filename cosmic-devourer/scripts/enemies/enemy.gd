
extends CharacterBody2D

@export var mass: float = 10.0
@export var radius: float = 30.0
@export var speed: float = 100.0
@export var acceleration: float = 500.0
@export var deceleration: float = 350.0

const XP_THRESHOLDS = [0, 100, 250, 450, 700]

var enemy_size: int = 1
var xp: float = 0.0

var direction: Vector2 = Vector2.ZERO
var target: Node2D = null
var impact_velocity: Vector2 = Vector2.ZERO
var impact_cooldown: float = 0.0
var collision_cooldown: float = 0.0
var evolution_time: float = 0.0

func _ready():
	update_from_xp()
	add_to_group("enemies")
	queue_redraw()
	direction = Vector2.from_angle(randf_range(0.0, TAU))

func update_from_xp():
	var previous_size = enemy_size
	var new_size = 1

	for i in range(XP_THRESHOLDS.size()):
		if xp >= XP_THRESHOLDS[i]:
			new_size = i + 1

	enemy_size = new_size
	radius = 30.0 + (enemy_size - 1) * 10.0

	$CollisionShape2D.shape.radius = radius

	if enemy_size > previous_size:
		evolution_time = 1.0

	queue_redraw()

func collect_xp(amount: float):
	xp += amount
	update_from_xp()

func reset_progression():
	xp = 0.0
	update_from_xp()
	target = null

func collect_mass(amount: float):
	mass += amount

func _process(delta):
	if evolution_time > 0:
		evolution_time = maxf(evolution_time - delta, 0.0)
		queue_redraw()

func _draw():
	if evolution_time > 0:
		var progress = 1.0 - evolution_time
		var ring_radius = radius + 15.0 + progress * 35.0

		draw_arc(
			Vector2.ZERO,
			ring_radius,
			0.0,
			TAU,
			64,
			Color(1.0, 0.55, 0.4, evolution_time),
			4.0
		)
	draw_circle(Vector2.ZERO, radius, Color(0.55, 0.35, 0.35))
	draw_circle(Vector2(-5, -5), radius * 0.25, Color(0.35, 0.20, 0.20))

func _physics_process(delta):
	if collision_cooldown > 0:
		collision_cooldown -= delta

	if target == null or not is_instance_valid(target):
		find_target()

	if target != null:
		direction = global_position.direction_to(target.global_position)
	else:
		if randf() < 0.02:
			direction = Vector2.from_angle(randf_range(0.0, TAU))

	var target_velocity = direction * speed

	if direction != Vector2.ZERO:
		velocity = velocity.move_toward(
			target_velocity,
			acceleration * delta
		)
	else:
		velocity = velocity.move_toward(
			Vector2.ZERO,
			deceleration * delta
		)

	move_and_slide()
	handle_body_collisions()

	if global_position.x < -100 or global_position.x > 2020 or global_position.y < -100 or global_position.y > 1180:
		direction = global_position.direction_to(Vector2(960, 540))

func apply_impact(force: Vector2):
	velocity += force

func handle_body_collisions():
	if collision_cooldown > 0:
		return

	for i in range(get_slide_collision_count()):
		var collision = get_slide_collision(i)
		var other = collision.get_collider()

		if not other is CharacterBody2D:
			continue

		if not other.is_in_group("enemies") and not other.is_in_group("player"):
			continue

		if other.collision_cooldown > 0:
			continue

		collision_cooldown = 0.35
		other.collision_cooldown = 0.35

		var other_size = other.player_size if other.is_in_group("player") else other.enemy_size
		var normal = collision.get_normal()

		if enemy_size == other_size:
			apply_impact(normal * 300.0)
			other.apply_impact(-normal * 300.0)

		elif enemy_size > other_size:
			collect_xp(other.xp * 0.5)
			other.reset_progression()

		else:
			other.collect_xp(xp * 0.5)
			reset_progression()

		break


func find_target():
	target = null
	var closest_distance = INF

	for asteroid in get_tree().get_nodes_in_group("asteroids"):
		if asteroid.asteroid_size <= enemy_size:
			var distance = global_position.distance_to(asteroid.global_position)

			if distance < closest_distance:
				closest_distance = distance
				target = asteroid

	if target != null:
		return

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy == self:
			continue

		if enemy.enemy_size < enemy_size:
			var distance = global_position.distance_to(enemy.global_position)

			if distance < closest_distance:
				closest_distance = distance
				target = enemy
