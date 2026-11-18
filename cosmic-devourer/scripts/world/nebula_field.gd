
extends Node2D

@export var nebula_count: int = 5
@export var area_size: Vector2 = Vector2(1920, 1080)

func _ready():
	queue_redraw()

func _draw():
	var rng = RandomNumberGenerator.new()
	rng.seed = 54321

	var colors = [
		Color(0.35, 0.18, 0.65),
		Color(0.12, 0.35, 0.65),
		Color(0.55, 0.18, 0.35)
	]

	for i in range(nebula_count):
		var center = Vector2(
			rng.randf_range(150.0, area_size.x - 150.0),
			rng.randf_range(150.0, area_size.y - 150.0)
		)

		var base_radius = rng.randf_range(100.0, 320.0)
		var color = colors[i % colors.size()]
		var intensity = rng.randf_range(0.7, 1.3)

		for j in range(25):
			var offset = Vector2(
				rng.randf_range(-base_radius * 0.8, base_radius * 0.8),
				rng.randf_range(-base_radius * 0.45, base_radius * 0.45)
			)

			var radius = rng.randf_range(
				base_radius * 0.3,
				base_radius
			)

			var alpha = rng.randf_range(0.008, 0.025) * intensity
			var nebula_color = Color(
				color.r,
				color.g,
				color.b,
				alpha
			)

			draw_circle(center + offset, radius, nebula_color)
