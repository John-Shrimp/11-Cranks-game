extends MeshInstance2D


var shop = false

func wipe_up(duration: float = 0.5) -> void:
	material.set_shader_parameter("progress", 0.0)
	var tween := create_tween()
	tween.tween_property(material, "shader_parameter/progress", 1.0, duration)
	await get_tree().create_timer(0.6).timeout
	shop = true

func wipe_down(duration: float = 0.5) -> void:
	material.set_shader_parameter("progress", 1.0)
	var tween := create_tween()
	tween.tween_property(material, "shader_parameter/progress", 0.0, duration)
	await get_tree().create_timer(0.6).timeout
	shop = false

func _on_timer_nextround() -> void:
	wipe_up()
	$"../Nextround".visible = true
	$"../Nextround".disabled = false

func _on_nextround_pressed() -> void:
	wipe_down()
	$"../Nextround".visible = false
	$"../Nextround".disabled = true
