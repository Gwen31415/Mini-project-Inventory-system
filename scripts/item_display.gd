class_name ItemDisplay extends TextureRect

var stack : ItemStack


func _init(item_stack : ItemStack, cell_size : int ) -> void:
	self.stack = item_stack
	self.texture = item_stack.item.icon
	self.position = Vector2(item_stack.position * cell_size)
	self.size = item_stack.item.shape * cell_size


func _get_drag_data(_at_position: Vector2) -> Variant:

	var drag_data = DragData.new()
	drag_data.stack = self.stack
	drag_data.source = get_parent().get_parent()
	
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	return drag_data
	
func _notification(what: int) -> void:
	
	if what == NOTIFICATION_DRAG_END :
		mouse_filter = Control.MOUSE_FILTER_PASS
