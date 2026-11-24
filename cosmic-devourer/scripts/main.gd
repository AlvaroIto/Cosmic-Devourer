extends Node2D

@export var asteroid_scene: PackedScene
@export var asteroid_count: int = 60
@export var enemy_scene: PackedScene
@export var enemy_count: int = 5

func _ready():
	var player = get_tree().get_first_node_in_group("player")
	player.position = Vector2(3000, 3000)

	for i in range(asteroid_count):
		spawn_asteroid()

	for i in range(enemy_count):
		spawn_enemy()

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

func _process(_delta):
	maintain_asteroids()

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

		if new_position.distance_to(player.position) > 200.0:
			break

	enemy.position = new_position
	add_child(enemy)
