extends Node2D

var bonus_points = 0
var tutorialed = false
@export var gear: PackedScene
@export var dead_end_gear: PackedScene
@export var smol_dead_end_gear: PackedScene
@export var big_dead_end_gear: PackedScene
@export var smolgear: PackedScene
@export var biggear: PackedScene
@export var goldengear: PackedScene
@export var smolgoldengear: PackedScene
@export var biggoldengear: PackedScene
@export var bigmagnetgear: PackedScene
@export var smolmagnetgear: PackedScene
@export var magnetgear: PackedScene
var held_gear = false
var phase = "build"
var available_gears = {"gears": 1, "smolgears": 0, "biggears": 0, "goldengears": 0, "goldensmolgears": 0, "goldenbiggears": 0, "deadendgear": 0, "smoldeadendgear": 0, "bigdeadendgear": 0, "magnetgear": 0, "smolmagnetgear": 0, "bigmagnetgear":0}
@onready var gear_scenes = {"gears": gear, "smolgears": smolgear, "biggears": biggear, "goldengears": goldengear, "goldensmolgears": smolgoldengear, "goldenbiggears": biggoldengear, "deadendgear": dead_end_gear, "smoldeadendgear": smol_dead_end_gear, "bigdeadendgear": big_dead_end_gear, "magnetgear": magnetgear, "smolmagnetgear": smolmagnetgear,"bigmagnetgear": bigmagnetgear}
@export var inventory_item : PackedScene
@export var gearsprite : Texture2D
@export var smolgearsprite : Texture2D
@export var biggearsprite : Texture2D
@export var goldengearsprite: Texture2D
@export var bigmagnetgearsprite: Texture2D
@export var smolmagnetgearsprite: Texture2D
@export var magnetgearsprite: Texture2D
@export var smolgoldengearsprite: Texture2D
@export var biggoldengearsprite: Texture2D
@export var dead_end_gear_sprite: Texture2D
@export var smol_dead_end_gear_sprite: Texture2D
@export var big_dead_end_gear_sprite: Texture2D
@onready var gear_textures = {"gears": gearsprite, "smolgears": smolgearsprite, "biggears": biggearsprite, "goldengears": goldengearsprite, "goldensmolgears": smolgoldengearsprite, "goldenbiggears": biggoldengearsprite, "deadendgear": dead_end_gear_sprite, "smoldeadendgear": smol_dead_end_gear_sprite, "bigdeadendgear": big_dead_end_gear_sprite, "magnetgear": magnetgearsprite, "smolmagnetgear": smolmagnetgearsprite, "bigmagnetgear": bigmagnetgearsprite}
@export var shop_item: PackedScene
@export var highvoltagetransformersprite : Texture2D
@export var lubricatedbearingssprite : Texture2D
@export var crackedteethsprite : Texture2D
@export var efficiencyincentivesprite : Texture2D
@export var hurrysprite : Texture2D
@onready var gear_prices = {"gears": 25, "smolgears": 20, "biggears": 35, "goldengears": 20, "goldensmolgears": 18, "goldenbiggears": 25, "deadendgear": 20, "smoldeadendgear" : 10, "bigdeadendgear": 30, "magnetgear": 25, "smolmagnetgear": 20, "bigmagnetgear": 35}
@onready var owned_trinkets = {"High voltage transformer": 0, "Lubricated bearings": 0, "Cracked teeth": 0, "Efficiency incentive": 0, "Hurry!": 0}
@onready var trinket_textures = {"High voltage transformer": highvoltagetransformersprite, "Lubricated bearings": lubricatedbearingssprite, "Cracked teeth": crackedteethsprite, "Efficiency incentive": efficiencyincentivesprite, "Hurry!": hurrysprite}
@onready var trinket_prices = {"High voltage transformer": 15, "Lubricated bearings": 35, "Cracked teeth": 15, "Efficiency incentive": 25, "Hurry!": 25}
@onready var trinket_descriptions = {"High voltage transformer": "Steps up voltage to increase points per rotation by 3 for all gears.", "Lubricated bearings": "Decreases turning friction by 75%", "Cracked teeth": "+300 initial points, -3 points per rotation", "Efficiency incentive": "+8 per rotation for any gear that has at least 2 other gears connecting to it", "Hurry!": "Golden gears generate x2 money in the last 3 seconds, stacks additively, so 2 copies of this = x3"}
@onready var gear_descriptions = {"gears": "+10 points per rotation.", "smolgears": "+4 points per rotation, completes rotations twice as fast as normal gears", "biggears": "+26 points per rotation, rotates half as fast as normal gears.", "goldengears": "+$1 per rotation", "goldensmolgears": "+$0.5 per rotations, rotates 2x faster than normal gears", "goldenbiggears": "+$3 per rotation, rotates 0.5x as fast as normal gears", "deadendgear": "+10 per rotation, you can't attach any other gears to this gear", "smoldeadendgear": "+4 per rotation, rotates 2x as fast as normal gears, you can't attach gears to this gear", "bigdeadendgear": "24 points per rotation, rotates 0.5x as fast as normal gears, you can't attach gears to this gear", "magnetgear": "+20 points per rotation, can only connect to gears of the same size", "smolmagnetgear": "+10 points per rotation, rotates 2x as fast as normal gears, can only connect to gears of the same size", "bigmagnetgear": "+35 points per rotation, rotates 0.5x as fast as normal gears, can only be attached to gears of the same size"}

func _ready() -> void:
	update_inventory()

func update_trinket_effects():
	bonus_points = owned_trinkets["High voltage transformer"] * 3 - owned_trinkets["Cracked teeth"] * 3
	$Crank.friction = 12 * pow(0.25, owned_trinkets["Lubricated bearings"])
	
func update_trinket_shop():
	for new_inventory_trinket in $Shop/Trinketitems.get_children():
		new_inventory_trinket.queue_free()
	var choices = trinket_prices.keys()
	choices.shuffle()
	choices = choices.slice(0, 3)
	for trinket_type in choices:
		var new_inventory_trinket = shop_item.instantiate()
		new_inventory_trinket.set_meta("price", trinket_prices[trinket_type])
		$Shop/Trinketitems.add_child(new_inventory_trinket)
		var sprite = new_inventory_trinket.get_node("Sprite2D")
		sprite.texture = trinket_textures[trinket_type]
		var count = new_inventory_trinket.get_node("Label")
		count.text = "$" + str(trinket_prices[trinket_type])
		new_inventory_trinket.tooltip_text = trinket_descriptions[trinket_type]
		new_inventory_trinket.pressed.connect($Timer.buy_trinket.bind(trinket_type, trinket_prices[trinket_type]))

func update_shop():
	for new_inventory_gear in $Shop/Items.get_children():
		new_inventory_gear.queue_free()
	var choices = gear_prices.keys()
	choices.shuffle()
	choices = choices.slice(0, 5)
	var normalgears = ["gears", "smolgears", "biggears"]
	var chosen_gear = normalgears.pick_random()
	if chosen_gear in choices:
		choices.erase(chosen_gear)
	choices = choices.slice(0, 4)
	choices.append(chosen_gear)
	for gear_type in choices:
		var new_inventory_gear = shop_item.instantiate()
		new_inventory_gear.set_meta("price", gear_prices[gear_type])
		$Shop/Items.add_child(new_inventory_gear)
		var sprite = new_inventory_gear.get_node("Sprite2D")
		sprite.texture = gear_textures[gear_type]
		var count = new_inventory_gear.get_node("Label")
		count.text = "$" + str(gear_prices[gear_type])
		new_inventory_gear.tooltip_text = gear_descriptions[gear_type]
		new_inventory_gear.pressed.connect($Timer.buy_gear.bind(gear_type, gear_prices[gear_type]))

func update_trinket_inventory():
	for new_inventory_trinket in $Trinkets.get_children():
		new_inventory_trinket.queue_free()
	for trinket_type in owned_trinkets:
		if owned_trinkets[trinket_type] > 0:
			var new_inventory_trinket = inventory_item.instantiate()
			$Trinkets.add_child(new_inventory_trinket)
			var sprite = new_inventory_trinket.get_node("Sprite2D")
			sprite.texture = trinket_textures[trinket_type]
			var count = new_inventory_trinket.get_node("Label")
			count.text = "x" + str(owned_trinkets[trinket_type])
			new_inventory_trinket.tooltip_text = trinket_descriptions[trinket_type]

func update_inventory():
	for new_inventory_gear in $Inventory.get_children():
		new_inventory_gear.queue_free()
	for gear_type in available_gears:
		if available_gears[gear_type] > 0:
			var new_inventory_gear = inventory_item.instantiate()
			$Inventory.add_child(new_inventory_gear)
			var sprite = new_inventory_gear.get_node("Sprite2D")
			sprite.texture = gear_textures[gear_type]
			var count = new_inventory_gear.get_node("Label")
			count.text = "x" + str(available_gears[gear_type])
			new_inventory_gear.tooltip_text = gear_descriptions[gear_type]
			new_inventory_gear.pressed.connect(spawn_gear.bind(gear_type))

func spawn_gear(gear_type):
	if held_gear == false and phase == "build" and available_gears[gear_type] > 0:
		$PickupSound.play()
		available_gears[gear_type] -= 1
		var new_gear_type = gear_scenes[gear_type].instantiate()
		new_gear_type.gear_type = gear_type
		add_child(new_gear_type)
		held_gear = true
		update_inventory()
		if has_node("Tutorial 1"):
			$"Tutorial 1".queue_free()
			$"Tutorial 2".visible = true

func checkforstartingpoints():
	$Score.add(owned_trinkets["Cracked teeth"] * 300)

func reset():
	held_gear = false

func _process(delta: float) -> void:
	if phase == "build" and $Screenwipe.shop == true:
		$Shop.visible = true
		if has_node("Tutorial 3"):
			$"Tutorial 3".visible = true
			tutorialed = true
		for thing in $Shop/Items.get_children():
			var price = thing.get_meta("price")
			if price > $Timer.money:
				thing.disabled = true
				thing.modulate = Color(0.4, 0.4, 0.4)
			else:
				thing.disabled = false
				thing.modulate = Color.WHITE
		for thing in $Shop/Trinketitems.get_children():
			var price = thing.get_meta("price")
			if price > $Timer.money:
				thing.disabled = true
				thing.modulate = Color(0.4, 0.4, 0.4)
			else:
				thing.disabled = false
				thing.modulate = Color.WHITE
	else:
		$Shop.visible = false
		if tutorialed == true and has_node("Tutorial 3"):
			print("goddamnit you stupid bug stop making my code not work")
			$"Tutorial 3".queue_free()
