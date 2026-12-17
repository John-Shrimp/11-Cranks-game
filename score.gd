extends Label

var score = 0
var displayed_score = 0.0

func _process(delta: float) -> void:
	displayed_score = lerpf(displayed_score, score, delta*10.0)
	text = str(roundi(displayed_score))


func add(x):
	score += x
	if x > 0:
		$Pointssound.pitch_scale = clampf(0.7 +(x/75.0), 0.7, 2.5)
		var volume_db = clampf(5.0 + (x / 5.0), 5.0, 20.0)
		$Pointssound.volume_db = volume_db -4
		
		$Pointssound.play()
