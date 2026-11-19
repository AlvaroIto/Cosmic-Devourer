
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

		# Massa difusa da nebulosa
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

		# Regiões de brilho
		for j in range(8):
			var offset = Vector2(
				rng.randf_range(-base_radius * 0.5, base_radius * 0.5),
				rng.randf_range(-base_radius * 0.3, base_radius * 0.3)
			)

			var glow_radius = rng.randf_range(8.0, 25.0)
			var glow_color = Color(
				min(color.r * 1.5, 1.0),
				min(color.g * 1.5, 1.0),
				min(color.b * 1.5, 1.0),
				rng.randf_range(0.025, 0.06)
			)

			draw_circle(center + offset, glow_radius, glow_color)

		# Partículas de poeira
		for j in range(60):
			var dust_offset = Vector2(
				rng.randf_range(-base_radius * 0.75, base_radius * 0.75),
				rng.randf_range(-base_radius * 0.35, base_radius * 0.35)
			)

			var dust_radius = rng.randf_range(1.0, 3.5)
			var dust_alpha = rng.randf_range(0.04, 0.12)

			var dust_color = Color(
				min(color.r + 0.25, 1.0),
				min(color.g + 0.25, 1.0),
				min(color.b + 0.25, 1.0),
				dust_alpha
			)

			draw_circle(
				center + dust_offset,
				dust_radius,
				dust_color
			)
