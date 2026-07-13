extends Node2D

const INVENTORY_WINDOW_SCENE = preload("res://scenes/ui/inventory_window.tscn")
var is_inventory_opened : bool = false

var nearest_chest_dist : int
var nearest_chest_index : int

func _ready() -> void :
	pass
	
func close_inventory() -> void :
	for child in $UiLayer/UiStorage.get_children() :
		child.queue_free()
	
func toggle_inventory() -> void :
	if is_inventory_opened :
		close_inventory()
	else :
		var inventory_window = INVENTORY_WINDOW_SCENE.instantiate()
		inventory_window.name = "PlayerInventoryWindow"
		$UiLayer/UiStorage.add_child(inventory_window)
		inventory_window.initialize($Entity/Player/Inventory)
		
func toggle_chest_inventory() -> void :
	
	if is_inventory_opened :
		close_inventory()
	else :
			nearest_chest_dist = $Entity/Player.REACH * $Entity/Player.REACH
			nearest_chest_index = -1
			for chest_index in range($Storage.get_children().size()) :
				var diff = $Storage.get_children()[chest_index].position - $Entity/Player.position
				var dist = diff.x * diff.x + diff.y * diff.y
				if nearest_chest_dist > dist :
					nearest_chest_dist = dist
					nearest_chest_index = chest_index
					
			if nearest_chest_index != -1 :
				
				toggle_inventory()
				
				var target_chest = $Storage.get_children()[nearest_chest_index]
			
				var inventory_window = INVENTORY_WINDOW_SCENE.instantiate()
				inventory_window.name = "ChestInventoryWindow"
				$UiLayer/UiStorage.add_child(inventory_window)
				inventory_window.initialize(target_chest.get_node("Inventory"))
			
				var screen_size = get_viewport().get_visible_rect().size
				inventory_window.position = Vector2(screen_size.x - inventory_window.size.x - 20, 0)
				
	
func _input(event: InputEvent) -> void :
	
	if event.is_action_pressed("inventory") :
		toggle_inventory()
		is_inventory_opened = !is_inventory_opened
		
	elif event.is_action_pressed("interact") :
		toggle_chest_inventory()
		
		is_inventory_opened = !is_inventory_opened
		
		
func _process(delta: float) -> void:
	
	if nearest_chest_index == -1:
		return
	
	var diff = $Storage.get_children()[nearest_chest_index].position - $Entity/Player.position
	var dist = diff.x * diff.x + diff.y * diff.y
	
	if sqrt(dist) > $Entity/Player.REACH :
		close_inventory()

	
