class_name InventoryPanel extends Control

@export var color1 = Color8(200, 40, 0, 200)
@export var color2 = Color8(100,20,0,200)

const cell_size = 32
const line_thickness = 3

@onready var items_list = $Items

var inventory

func initialize(inv : Inventory) -> void :
	inventory = inv
	refresh_items()
	self.size = Vector2(cell_size * (inventory.grid_size.x), cell_size * (inventory.grid_size.y))

	
func _draw() -> void :
	draw_rect(
		Rect2i(
			Vector2(0,0),
			self.size)
			,color1
			)
	
	for x in range(inventory.grid_size.x + 1) :
		var begin = Vector2(x * cell_size, 0)
		var end = Vector2(x * cell_size, cell_size * (inventory.grid_size.y ))
		draw_line(begin, end, color2, line_thickness)
	for y in range(inventory.grid_size.y + 1) :
		var begin = Vector2(0, y * cell_size)
		var end = Vector2(cell_size * (inventory.grid_size.x), y * cell_size)
		draw_line(begin, end, color2, line_thickness)
		
func refresh_items() -> void :
	
	for child in items_list.get_children() :
		child.queue_free()
		
	for item_stack in inventory.stacks :
		var new_item_texture = ItemDisplay.new(item_stack, cell_size)
		
		
		if item_stack.quantity > 1 :
			var new_item_label = Label.new()
			new_item_label.text = str(item_stack.quantity)
			new_item_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			new_item_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
			new_item_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
			new_item_texture.add_child(new_item_label)
		
		items_list.add_child(new_item_texture)
		
func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	if not data is DragData :
		return false
	
	var target_position = Vector2i(int(at_position.x) / cell_size, int(at_position.y) / cell_size)
	var ignored_index = -1
	if self.inventory == data.source.inventory :
		ignored_index = data.source.inventory.stacks.find(data.stack)
	return self.inventory.can_place_at(data.stack.item, target_position, ignored_index)
		
func _drop_data(at_position: Vector2, data: Variant) -> void:
	
	var target_position = Vector2i(int(at_position.x) / cell_size, int(at_position.y) / cell_size)
	
	data.source.inventory.remove_item_at(data.source.inventory.stacks.find(data.stack), data.stack.quantity - self.inventory.add_item_at(data.stack.item, data.stack.quantity, target_position, inventory.stacks.find(data.stack)), data.stack.position)
	
	refresh_items()
	data.source.refresh_items()
