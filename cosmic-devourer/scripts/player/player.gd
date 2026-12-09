
extends CharacterBody2D

@export var speed: float = 300.0
@export var acceleration: float = 500.0
@export var deceleration: float = 350.0
@export var mass: float = 10.0
@export var gravity_range_base: float = 0
@export var gravity_range_per_mass: float = 0
@export var camera_zoom_min: float = 0.65
@export var camera_zoom_mass_factor: float = 0.003
@export var camera_zoom_smoothing: float = 2.0

const XP_THRESHOLDS = [0, 100, 250, 450, 700]

var player_size: int = 1
var xp: float = 0.0
var collision_cooldown: float = 0.0
var xp_label: Label
var xp_bar: ProgressBar
var xp_feedback_label: Label
var evolution_time: float = 0.0
var evolution_label: Label

func _ready():
	create_xp_hud()
	update_from_xp()

func _physics_process(delta):
	if collision_cooldown > 0:
		collision_cooldown -= delta

	var direction = Input.get_vector(
		"ui_left",
		"ui_right",
		"ui_up",
		"ui_down"
	)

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
	update_camera_zoom(delta)

func collect_xp(amount: float):
	xp += amount
	update_from_xp()

	xp_feedback_label.text = "+%d XP" % int(amount)

func update_from_xp():
	var previous_size = player_size
	var new_size = 1

	for i in range(XP_THRESHOLDS.size()):
		if xp >= XP_THRESHOLDS[i]:
			new_size = i + 1

	player_size = new_size

	var player_radius = 30.0 + (player_size - 1) * 10.0
	$CollisionShape2D.shape.radius = player_radius

	if player_size > previous_size:
		evolution_time = 1.0
		evolution_label.text = "TAMANHO %d!" % player_size
		evolution_label.modulate.a = 1.0

	queue_redraw()
	update_xp_hud()

func create_xp_hud():
	var canvas = CanvasLayer.new()
	canvas.layer = 10
	add_child(canvas)

	xp_label = Label.new()
	xp_label.position = Vector2(20, 20)
	xp_label.add_theme_font_size_override("font_size", 18)
	canvas.add_child(xp_label)

	xp_bar = ProgressBar.new()
	xp_bar.position = Vector2(20, 55)
	xp_bar.size = Vector2(280, 22)
	xp_bar.show_percentage = false
	canvas.add_child(xp_bar)

	xp_feedback_label = Label.new()
	xp_feedback_label.position = Vector2(20, 85)
	xp_feedback_label.add_theme_font_size_override("font_size", 16)
	canvas.add_child(xp_feedback_label)
	
	evolution_label = Label.new()
	evolution_label.position = Vector2(20, 115)
	evolution_label.add_theme_font_size_override("font_size", 22)
	evolution_label.add_theme_color_override("font_color", Color(0.5, 0.85, 1.0))
	canvas.add_child(evolution_label)

func update_xp_hud():
	if xp_label == null:
		return

	if player_size < 5:
		var current_threshold = XP_THRESHOLDS[player_size - 1]
		var next_threshold = XP_THRESHOLDS[player_size]

		xp_label.text = "Tamanho %d | XP: %d / %d" % [
			player_size,
			int(xp),
			next_threshold
		]

		xp_bar.max_value = next_threshold - current_threshold
		xp_bar.value = xp - current_threshold
	else:
		xp_label.text = "Tamanho máximo | XP: %d" % int(xp)
		xp_bar.max_value = 100
		xp_bar.value = 100

func reset_progression():
	xp = 0.0
	update_from_xp()

func _process(delta):
	if evolution_time > 0:
		evolution_time = maxf(evolution_time - delta, 0.0)
		queue_redraw()

		if evolution_label != null:
			evolution_label.modulate.a = evolution_time

func handle_body_collisions():
	if collision_cooldown > 0:
		return

	for i in range(get_slide_collision_count()):
		var collision = get_slide_collision(i)
		var other = collision.get_collider()

		if not other is CharacterBody2D:
			continue

		if not other.is_in_group("enemies"):
			continue

		if other.collision_cooldown > 0:
			continue

		collision_cooldown = 0.35
		other.collision_cooldown = 0.35

		var normal = collision.get_normal()

		if player_size == other.enemy_size:
			apply_impact(normal * 300.0)
			other.apply_impact(-normal * 300.0)

		elif player_size > other.enemy_size:
			collect_xp(other.xp * 0.5)
			other.reset_progression()

		else:
			other.collect_xp(xp * 0.5)
			reset_progression()

		break


func apply_impact(force: Vector2):
	velocity += force


func _draw():
	var gravity_range = gravity_range_base + (mass - 10.0) * gravity_range_per_mass
	var player_radius = 30.0 + (player_size - 1) * 10.0

	# Efeito visual de evolução
	if evolution_time > 0:
		var progress = 1.0 - evolution_time
		var ring_radius = player_radius + 15.0 + progress * 35.0

		draw_arc(
			Vector2.ZERO,
			ring_radius,
			0.0,
			TAU,
			64,
			Color(0.4, 0.8, 1.0, evolution_time),
			4.0
		)

	# Alcance da gravidade
	draw_arc(
		Vector2.ZERO,
		gravity_range,
		0.0,
		TAU,
		64,
		Color(0.4, 0.7, 1.0, 0.3),
		2.0
	)

	# Corpo do jogador
	draw_circle(Vector2.ZERO, player_radius, Color(0.35, 0.35, 0.35))
	draw_circle(Vector2(-10, -8), 5.0, Color(0.22, 0.22, 0.22))
	draw_circle(Vector2(9, 5), 7.0, Color(0.22, 0.22, 0.22))
	draw_circle(Vector2(3, -13), 3.0, Color(0.18, 0.18, 0.18))

func update_camera_zoom(delta: float):
	var camera = get_node_or_null("Camera2D")

	if camera == null:
		return

	var target_zoom = 1.0 / (1.0 + (mass - 10.0) * camera_zoom_mass_factor)
	target_zoom = max(target_zoom, camera_zoom_min)

	var zoom_target = Vector2(target_zoom, target_zoom)

	camera.zoom = camera.zoom.lerp(
		zoom_target,
		clamp(camera_zoom_smoothing * delta, 0.0, 1.0)
	)
