extends Button




func _on_pressed() -> void:
	var main = get_parent()
	if main.phase == "build" and main.held_gear == false:
		$"321!".visible = true
		$"321!/Timer".start()
		$"../Timer/Timer".start(15.0)
		get_tree().paused = true
		disabled = true
		main.phase = "play"
		main.checkforstartingpoints()
		if has_node("../Tutorial 2"):
			$"../Tutorial 2".queue_free()
