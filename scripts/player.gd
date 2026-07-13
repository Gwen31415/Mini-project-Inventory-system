extends CharacterBody2D

@export var SPEED = 300.0
@export var REACH = 100

func _physics_process(_delta: float) -> void:

	
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	velocity = direction * SPEED
	
	move_and_slide()

func _ready() -> void:
	var branch_item = preload("res://resources/items/branch.tres")
	$Inventory.add_item(branch_item, 5)
	
	var fabric_item = preload("res://resources/items/fabric.tres")
	$Inventory.add_item(fabric_item, 10)
	
	var rock_item = preload("res://resources/items/rock.tres")
	$Inventory.add_item(rock_item, 10)
	
	
	print("=== Player ===")
	print("Grid: ", $Inventory.grid)
	print("Stacks: ", $Inventory.stacks.size())
