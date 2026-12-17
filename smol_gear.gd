extends Node2D

@export var gear_ratio = 2.0
@export var driving_gear: Node2D
@export var teeth = 4
@export var gear_radius = 35
@export var points_per_rotation = 4
var last_rotation = 0
var rotation_progress = 0
var revolutions = 0
var placed = false
var directions = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]

func _process(delta: float) -> void:
	if placed == true:
		global_rotation = -driving_gear.global_rotation * gear_ratio -(PI/teeth)
		var rotation_change = angle_difference(last_rotation, global_rotation)
		rotation_progress += rotation_change
		if abs(rotation_progress) >= TAU:
			revolutions += 1
			rotation_progress -= TAU * sign(rotation_progress)
			print(revolutions)
			$"../Score".add(points_per_rotation)
		last_rotation = global_rotation
	else:
		global_position = get_global_mouse_position()
		if Input.is_action_just_pressed("LMB"):
			var installed_gears = get_tree().get_nodes_in_group("installed_gears")
			var closest_distance = INF
			var closest_position = Vector2.ZERO
			var closest_gear = null
			for gear in installed_gears:
				for direction in directions:
					var snap_position = gear.global_position + direction * (gear.gear_radius + gear_radius)
					var distance = snap_position.distance_to(get_global_mouse_position())
					if distance < closest_distance:
						closest_distance = distance
						closest_position = snap_position
						closest_gear = gear
			if closest_distance < 30 and closest_gear != null:
				global_position = closest_position
				driving_gear = closest_gear
				gear_ratio = float(driving_gear.teeth)/float(teeth)
				placed = true
				add_to_group("installed_gears")
