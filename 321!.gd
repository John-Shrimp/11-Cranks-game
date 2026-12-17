extends Node2D



func _on_timer_timeout() -> void:
	get_tree().paused = false
	visible = false

func _process(delta: float) -> void:
	$Label.text = str(snapped($Timer.time_left, 0))
	
