extends CanvasLayer

@onready var inventoryGrid = $inventory;
var inventory
var hotbarsSlots
var invetorySlots

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	inventory = $Node.Items
	var i = 0
	for item in inventory:
		$hotbar.get_child(i).item = item
		i += 1


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("invertory_input"):
		inventoryGrid.visible = !inventoryGrid.visible
