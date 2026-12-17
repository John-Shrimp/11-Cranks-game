extends Node2D

@export var teeth = 8
@export var gear_radius = 54.0
var dragging = false
var grab_offset = 0
var follow_strength = 8
var angular_velocity = 0
var friction = 12.0
var max_speed = 30
var acceleration = 60
var last_mouse_angle = 0
var mouse_angle = 0
var total_rotation = 0
var dead_end = false
var sizebased = false

func _on_button_button_down() -> void:
	var main = get_parent()
	if main.phase == "build":
		pass
	else:
		dragging = true
		last_mouse_angle = (get_global_mouse_position() - global_position).angle()
		grab_offset = last_mouse_angle - global_rotation

func _on_button_button_up() -> void:
	dragging = false

func _process(delta: float) -> void:
	if dragging == true:
		mouse_angle = (get_global_mouse_position() - global_position).angle()
		var target_velocity = angle_difference(last_mouse_angle, mouse_angle) / delta
		var target_rotation = mouse_angle - grab_offset
		var angle_error = angle_difference(global_rotation, target_rotation)
		target_velocity += angle_error * follow_strength
		target_velocity = clamp(target_velocity, -max_speed, max_speed)
		angular_velocity = clampf(angular_velocity, -max_speed, max_speed)
		angular_velocity = move_toward(angular_velocity, target_velocity, acceleration * delta)
		last_mouse_angle = mouse_angle
		
	else:
		angular_velocity = move_toward(angular_velocity, 0.0, friction * delta)
		angular_velocity = clampf(angular_velocity, -max_speed, max_speed)
	total_rotation += angular_velocity * delta
	global_rotation = total_rotation
	var speed = abs(angular_velocity)
	var progress = speed/max_speed
	var pitch = lerp(0.15, 3.5, progress)
	var volume = lerp(-20.0, 5.0, progress)
	$AudioStreamPlayer2D.pitch_scale = pitch
	$AudioStreamPlayer2D.volume_db = volume
	
