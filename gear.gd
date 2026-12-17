extends Node2D

@export var gear_ratio = 1.0
@export var driving_gear: Node2D
@export var teeth = 0
@export var gear_radius = 0
@export var points_per_rotation = 0
@export var dead_end = false
var last_rotation = 0.0
var rotation_progress = 0.0
var revolutions = 0
var placed = false
var directions = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]
var total_rotation = 0.0
@export var money_per_rotation = 0.0
@export var floating_points: PackedScene
var within_bounds = false
@export var sizebased = false
var gear_type = ""

func count_connections():
	var connections = 0
	for gear in get_tree().get_nodes_in_group("installed_gears"):
		if gear.name == "Crank":
			pass
		else:
			if gear.driving_gear == self:
				connections += 1
	return connections

			
func _process(delta: float) -> void:
	if placed == true:
		total_rotation = -driving_gear.total_rotation * gear_ratio -(PI/teeth)
		global_rotation = total_rotation
		var rotation_change = total_rotation - last_rotation
		rotation_progress += rotation_change
		if abs(rotation_progress) >= TAU:
			revolutions += 1
			rotation_progress -= TAU * sign(rotation_progress)
			var main = get_parent()
			if main.phase == "play":
				var efficiency_bonus_points = 0
				if count_connections() >= 2:
					efficiency_bonus_points = 8*main.owned_trinkets["Efficiency incentive"]
				var earned_points = points_per_rotation+main.bonus_points+efficiency_bonus_points
				$"../Score".add(earned_points)
				if earned_points > 0:
					var popup = floating_points.instantiate()
					main.add_child(popup)
					popup.global_position = global_position + Vector2(randf_range(-gear_radius, gear_radius), randf_range(-gear_radius, gear_radius))
					var label = popup.get_node("Label")
					label.text = "+" + str(earned_points)
				var money_multiplier = 1
				if $"../Timer/Timer".time_left <=3:
					money_multiplier += main.owned_trinkets["Hurry!"]
				$"../Timer".round_earnings += money_per_rotation * money_multiplier
				if money_per_rotation * money_multiplier > 0:
					var popup = floating_points.instantiate()
					main.add_child(popup)
					popup.global_position = global_position + Vector2(randf_range(-gear_radius, gear_radius), randf_range(-gear_radius, gear_radius))
					var label = popup.get_node("Label")
					label.text = "+$" + str(money_per_rotation * money_multiplier)
					if $"../Timer/Timer".time_left <=3 and main.owned_trinkets["Hurry!"] > 0:
						label.add_theme_color_override("font_color", Color.RED)
					else:
						label.add_theme_color_override("font_color", Color.YELLOW)
		last_rotation = total_rotation
	else:
		if Input.is_action_just_pressed("RMB"):
			var main = get_parent()
			main.available_gears[gear_type] += 1
			main.reset()
			main.update_inventory()
			$"../PickupSound".play()
			queue_free()
			return
		global_position = get_global_mouse_position()
		modulate = Color(1.0, 0.4, 0.4, 0.6)
		var installed_gears = get_tree().get_nodes_in_group("installed_gears")
		var closest_distance = INF
		var closest_position = Vector2.ZERO
		var closest_gear = null
		for gear in installed_gears:
			if gear.dead_end == true:
				continue
			else:
				if gear.teeth != teeth and (sizebased == true or gear.sizebased == true):	
					pass
				else:
					for direction in directions:
						var snap_position = gear.global_position + direction * (gear.gear_radius + gear_radius)
						var distance = snap_position.distance_to(get_global_mouse_position())
						if distance < closest_distance:
							closest_distance = distance
							closest_position = snap_position
							closest_gear = gear
		var overlapping = false
		for gear in installed_gears:
			var center_distance = closest_position.distance_to(gear.global_position)
			var combined_radius = gear.gear_radius + gear_radius
			if center_distance < (combined_radius-0.1):
				overlapping = true
		var main = get_parent()
		if closest_position.x - gear_radius >= 	main.get_node("BuildTopLeft").global_position.x and closest_position.x + gear_radius <= main.get_node("BuildBottomRight").global_position.x and closest_position.y - gear_radius >= main.get_node("BuildTopLeft").global_position.y and closest_position.y + gear_radius <= main.get_node("BuildBottomRight").global_position.y:
			within_bounds = true
		else:
			within_bounds = false
		if closest_distance < 30 and closest_gear != null and overlapping == false and within_bounds:
			modulate = Color(0.4, 1.0, 0.4, 0.6)
			global_position = closest_position
			driving_gear = closest_gear
			gear_ratio = float(driving_gear.teeth)/float(teeth)
			total_rotation = -driving_gear.total_rotation * gear_ratio -(PI/teeth)
			global_rotation = total_rotation
			if Input.is_action_just_pressed("LMB"):
				modulate = Color.WHITE
				$"../PlacementSound".play()
				placed = true
				last_rotation = total_rotation
				add_to_group("installed_gears")
				main = get_parent()
				main.reset()
	
				
