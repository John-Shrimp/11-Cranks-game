extends Node2D

@onready var main = get_parent()
var money = 25
var quota = 300
signal nextround
var current_round = 0
var quotas = [300, 900, 1800, 3000, 4500, 6500, 9000, 12000, 16000, 21000, 30000]
var quota_reached = false
var ownedgears = {"gears": 1, "smolgears": 0, "biggears": 0, "goldengears": 0, "goldensmolgears": 0, "goldenbiggears": 0, "deadendgear": 0, "smoldeadendgear": 0, "bigdeadendgear": 0, "magnetgear": 0, "smolmagnetgear": 0, "bigmagnetgear": 0}
var round_earnings = 0.0

func buy_trinket(trinket_type, price):
	if money >= price and main.phase == "build":
		money -= price
		main.owned_trinkets[trinket_type] += 1
		main.update_trinket_effects()
		main.update_trinket_inventory()
		$"../Buysound".play()

func buy_gear(gear_type, price):
	if money >= price and main.phase == "build":
		money -= price
		ownedgears[gear_type] += 1
		main.available_gears[gear_type] += 1
		main.update_inventory()
		$"../Buysound".play()

func lose():
	$"../Screenwipe".wipe_up()
	main.phase = "death"
	await get_tree().create_timer(1).timeout
	get_tree().change_scene_to_file("res://Scenes/you_lose!.tscn")
	
func win():
	$"../Screenwipe".wipe_up()
	main.phase = "won"
	await get_tree().create_timer(1).timeout
	get_tree().change_scene_to_file("res://Scenes/you_win!.tscn")

func _on_timer_timeout() -> void:
	if $"../Score".score >= quota:
		current_round += 1
		$Completedround.play()
		if current_round == quotas.size():
			win()
			return
		quota = quotas[current_round]
		var gears = get_tree().get_nodes_in_group("installed_gears")
		for gear in gears:
			if gear.name == "Crank":
				pass
			else:
				gear.queue_free()
		main.phase = "build"
		main.available_gears = ownedgears.duplicate()
		main.update_inventory()
		$"../Ready?".disabled = false
		$"../Score".score = 0
		quota_reached = false
		$"../Crank".global_rotation = 0
		$"../Crank".total_rotation = 0
		$"../Crank".angular_velocity = 0
		$"../Crank".dragging = false
		money += 50
		money += floori(round_earnings)
		round_earnings = 0.0
		main.update_shop()
		main.update_trinket_shop()
		nextround.emit()
	else:
		lose()

func _process(_delta: float) -> void:
	if $"../Score".score >= quota:
		$Quotabar.get_theme_stylebox("fill").bg_color = Color.GREEN
		if quota_reached == false:
			$Quotasound.play()
			quota_reached = true
		if main.phase == "play" and $Timer.time_left > 3:
			$Timer.start(3.0)
	else:
		$Quotabar.get_theme_stylebox("fill").bg_color = Color.RED
		
	$Quotabar.max_value = quota
	$Quotabar.value = $"../Score".score
	$RoundCounter.text = "Round " + str(current_round + 1) + "/11"
	$Quota.text = str(quota)
	$Label.text = str(snapped($Timer.time_left, 0.01))
	if main.phase == "play" and $Timer.time_left <= 3:
		$Label.modulate = Color.RED
	else:
		$Label.modulate = Color.WHITE
	$Money.text = "$" + str(money)
