class_name Inventory extends Node

@export var grid_size : Vector2i = Vector2i(5,5)

var stacks : Array = []
var grid : Array = []

signal inventory_changed

## return 0 if not, 1 if the item is compatible, and 2 if the place is free
func can_place_at(item : Item, position : Vector2i, ignored_index : int = -1) -> int:
	
	
	if position.x + item.shape.x > grid_size.x or position.y + item.shape.y > grid_size.y:
		return 0
	
	var stacks_index = grid[position.y * grid_size.x + position.x]
	if stacks_index != -1 :
		if stacks_index == ignored_index :
			return 2
		var compatible_item = item == stacks[stacks_index].item and stacks[stacks_index].quantity < item.max_stack
		if compatible_item :
			return 1
		
	for x_offset in range(item.shape.x) :
			for y_offset in range(item.shape.y) :
				stacks_index = grid[(position.y + y_offset) * grid_size.x + (position.x + x_offset)]
				if stacks_index != -1 and stacks_index != ignored_index:
					return 0
	return 2


## return what is lefting ( is there isn't enought room )
func add_item_at(item: Item, quantity : int, position : Vector2i, ignored_index : int = -1) -> int :
	
	var placement = can_place_at(item, position, ignored_index)
	
	if placement == 1 :
		var grid_index = grid[position.y * grid_size.x + position.x]
		var potential_quantity = stacks[grid_index].quantity + quantity
		stacks[grid_index].quantity = item.max_stack if potential_quantity > item.max_stack else potential_quantity
		
		return potential_quantity - item.max_stack if potential_quantity - item.max_stack > 0 else 0
		
	elif placement == 2 :
		var itemStack = ItemStack.new()
		itemStack.item = item
		itemStack.quantity = item.max_stack if quantity > item.max_stack else quantity
		itemStack.position = position
		stacks.append(itemStack)
		
		for x_offset in range(item.shape.x) :
			for y_offset in range(item.shape.y) :
				grid[(position.y + y_offset) * grid_size.x + (position.x + x_offset)] = stacks.size()-1	
				
		return quantity - itemStack.quantity
			
	return quantity
	
	
func search_for_place(item : Item) -> Vector2i:
	
	
	for y in range(grid_size.y - item.shape.y + 1):
		for x in range(grid_size.x - item.shape.x + 1):
			if can_place_at(item, Vector2i(x,y)):
				return Vector2i(x,y)
					
	return Vector2i(-1,-1)

## return what is lefting ( is there isn't enought room )
func add_item(item : Item, quantity : int) -> int:
	
	var remaining = quantity
	var place = search_for_place(item)
	
	while place != Vector2i(-1,-1) and remaining > 0:
		remaining = add_item_at(item,remaining,place)
		place = search_for_place(item)
	
	return remaining

## @return return what is realy removed ( if the demand is higher than the disponibility )
func remove_item_at(stacks_index : int, quantity : int, position : Vector2i) -> int :
	
	if stacks_index != -1:
		var potential_quantity = stacks[stacks_index].quantity - quantity
		if potential_quantity < 1 :
			
			for x_offset in range(stacks[stacks_index].item.shape.x) :
				for y_offset in range(stacks[stacks_index].item.shape.y) :
					var index = (position.y + y_offset) * grid_size.x + (position.x + x_offset)
					if grid[index] == stacks_index :
						grid[index] = -1	
			
			for i in range(grid.size()) :
				if grid[i] > stacks_index :
					grid[i] -= 1
			
			stacks.remove_at(stacks_index)

			return quantity + potential_quantity 
		
		else :
			stacks[stacks_index].quantity = potential_quantity
			return quantity

	return 0
	

func get_total_weight() -> float:
	var total_weight = 0
	
	for itemStack in stacks :
		total_weight += itemStack.item.weight * itemStack.quantity
	
	return total_weight
	
func _ready() -> void:
	grid.resize(grid_size.x * grid_size.y)
	grid.fill(-1)
	
	

	
