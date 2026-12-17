extends Control

func wipe_up(duration: float = 0.5) -> void:
	clip_contents = true
	var tween = create_tween()
	tween.tween_property(self, "size:y", 0.0, duration)
