extends Node2D

@export var asteroid_scene: PackedScene
@export var asteroid_count: int = 60
@export var enemy_scene: PackedScene
@export var enemy_count: int = 10
@export var enemy_respawn_delay: float = 3.0

var enemy_respawn_timer: float = 0.0
var enemy_respawn_pending: bool = false

@onready var space_background: Node2D = $SpaceBackground

var player: Node2D
var camera: Camera2D

const PARALLAX_NEBULA: float = 0.05
const PARALLAX_DISTANT: float = 0.20
const PARALLAX_FOREGROUND: float = 0.50

func _ready():
	player = get_tree().get_first_node_in_group("player")
	player.position = Vector2(3000, 3000)

	camera = player.get_node("Camera2D")

	for i in range(asteroid_count):
		spawn_asteroid()

	for i in range(enemy_count):
		spawn_enemy()

func _process(delta):
	maintain_asteroids()
	maintain_enemies(delta)
	update_background_parallax()

func update_background_parallax():
	var camera_position = camera.global_position

	space_background.get_node("NebulaLayer").global_position = camera_position * (1.0 - PARALLAX_NEBULA)

	space_background.get_node("DistantStarsLayer").global_position = camera_position * (1.0 - PARALLAX_DISTANT)

	space_background.get_node("ForegroundStarsLayer").global_position = camera_position * (1.0 - PARALLAX_FOREGROUND)


func spawn_asteroid():
	var asteroid = asteroid_scene.instantiate()

	var player = get_tree().get_first_node_in_group("player")
	var new_position = Vector2.ZERO

	while true:
		new_position = Vector2(
			randf_range(2700.0, 5900.0),
			randf_range(2700.0, 5900.0)
		)

		if new_position.distance_to(player.position) > 150.0:
			break

	if player.player_size == 1:
		asteroid.asteroid_size = 1
	elif player.player_size == 2:
		asteroid.asteroid_size = randi_range(1, 2)
	elif player.player_size == 3:
		asteroid.asteroid_size = randi_range(1, 3)
	else:
		asteroid.asteroid_size = randi_range(1, 4)

	asteroid.position = new_position
	add_child(asteroid)


func asteroid_collected():
	spawn_asteroid()


func maintain_asteroids():
	var asteroids = get_tree().get_nodes_in_group("asteroids")

	while asteroids.size() < asteroid_count:
		spawn_asteroid()
		asteroids = get_tree().get_nodes_in_group("asteroids")


func spawn_enemy():
	var enemy = enemy_scene.instantiate()
	var new_position = Vector2.ZERO
	var player = get_tree().get_first_node_in_group("player")

	while true:
		new_position = Vector2(
			randf_range(100.0, 5900.0),
			randf_range(100.0, 5900.0)
		)

		var safe_position = new_position.distance_to(player.position) > 200.0

		if safe_position:
			for other_enemy in get_tree().get_nodes_in_group("enemies"):
				if new_position.distance_to(other_enemy.position) < 200.0:
					safe_position = false
					break

		if safe_position:
			break

	enemy.position = new_position
	add_child(enemy)


func maintain_enemies(delta):
	var enemies = get_tree().get_nodes_in_group("enemies")

	if enemies.size() >= enemy_count:
		enemy_respawn_timer = 0.0
		enemy_respawn_pending = false
		return

	if not enemy_respawn_pending:
		enemy_respawn_timer = enemy_respawn_delay
		enemy_respawn_pending = true

	enemy_respawn_timer -= delta

	if enemy_respawn_timer <= 0.0:
		spawn_enemy()
		enemy_respawn_pending = false
