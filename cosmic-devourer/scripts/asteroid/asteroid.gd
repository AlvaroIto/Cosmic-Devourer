
extends Area2D

const ASTEROID_TEXTURES: Array[Texture2D] = [
	preload("res://assets/sprites/asteroids/Fragmento-1.png"),
	preload("res://assets/sprites/asteroids/Fragmento-2.png"),
	preload("res://assets/sprites/asteroids/Fragmento-3.png"),
	preload("res://assets/sprites/asteroids/Fragmento-4.png"),
	preload("res://assets/sprites/asteroids/Fragmento-5.png"),
]

@export var mass: float = 1.0
@export var radius: float = 8.0
@export var asteroid_size: int = 1
@export var gravity_force: float = 100.0

@onready var sprite: Sprite2D = $Sprite2D

var player: Node2D
var velocity: Vector2 = Vector2.ZERO
var fragment_velocity: Vector2 = Vector2.ZERO
var can_respawn: bool = true


func _ready():
	setup_by_size()
	update_from_mass()

	sprite.texture = ASTEROID_TEXTURES.pick_random()
	update_sprite_scale()

	add_to_group("asteroids")

	player = get_tree().get_first_node_in_group("player")
	velocity = Vector2.from_angle(randf_range(0.0, TAU)) * randf_range(20.0, 50.0)


func _physics_process(delta):
	if player == null:
		return

	var distance = global_position.distance_to(player.global_position)

	var gravity_range = player.gravity_range_base + (player.mass - 10.0) * player.gravity_range_per_mass

	if distance < gravity_range:
		var direction = global_position.direction_to(player.global_position)
		var force = gravity_force * (player.mass / 10.0)

		global_position += direction * force * delta

	global_position += fragment_velocity * delta
	global_position += velocity * delta

	if global_position.x < 0 or global_position.x > 6000 or global_position.y < 0 or global_position.y > 6000:
		queue_free()


func setup_by_size():
	match asteroid_size:
		1:
			mass = 1.0
			radius = 8.0
		2:
			mass = 5.0
			radius = 15.0
		3:
			mass = 15.0
			radius = 25.0
		4:
			mass = 40.0
			radius = 40.0


func get_xp_value() -> float:
	match asteroid_size:
		1:
			return 10.0
		2:
			return 25.0
		_:
			return 50.0


func update_from_mass():
	if mass < 10:
		radius = 8.0
	elif mass < 20:
		radius = 15.0
	elif mass < 30:
		radius = 25.0
	elif mass < 50:
		radius = 35.0
	else:
		radius = 45.0

	$CollisionShape2D.shape.radius = radius
	update_sprite_scale()


func update_sprite_scale():
	if sprite.texture == null:
		return

	var texture_size = sprite.texture.get_size()
	var diameter = radius * 2.0
	var scale_factor = diameter / max(texture_size.x, texture_size.y)

	sprite.scale = Vector2.ONE * scale_factor


func _on_body_entered(body):
	if body.is_in_group("player"):
		if body.player_size >= asteroid_size:
			body.collect_xp(get_xp_value())

			if asteroid_size > 1:
				break_apart()
			elif can_respawn:
				get_parent().asteroid_collected()

			queue_free()

	elif body.is_in_group("enemies"):
		if body.enemy_size >= asteroid_size:
			body.collect_xp(get_xp_value())

			if asteroid_size > 1:
				break_apart()

			queue_free()


func break_apart():
	print("Asteroide quebrando! Tamanho: ", asteroid_size)

	if asteroid_size <= 1:
		return

	for i in range(3):
		var fragment = get_parent().asteroid_scene.instantiate()

		fragment.asteroid_size = asteroid_size - 1
		fragment.can_respawn = false

		var angle = (TAU / 3.0) * i
		var direction = Vector2(cos(angle), sin(angle))

		get_parent().add_child(fragment)

		fragment.mass = mass / 3.0
		fragment.update_from_mass()

		fragment.global_position = global_position + direction * (radius + 30.0)
		fragment.fragment_velocity = direction * 150.0
