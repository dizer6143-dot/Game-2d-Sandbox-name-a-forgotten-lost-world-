extends CanvasLayer

@onready var inventoryGrid = $inventory;
@onready var craftGrid = $craft_grid
var inventory
var hotbarsSlots
var invetorySlots
var Slots :Array
var craft_list = ["copper_sword","gold_sword","iron_sword","wooden_sword","stick"]
var canPressed = true
var time1 = 0





# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i1 in $hotbar.get_children():
		Slots.append(i1)
	for i2 in $inventory.get_children():
		Slots.append(i2)
	print(Slots)


func addItem(item :Item) -> bool:
	for i in Slots:
		if i.item == null:
			i.item = item
			craft_check(item)
			return true
		elif i.item != null and i.item.ItemName == item.ItemName and i.count < i.item.maxItem:
			i.count = i.count + 1
			return true
		else:
			continue
	return false



func removeItem(item :Item):
	for i in Slots:
		if i.item != null and i.item.ItemName == item.ItemName:
			if i.count < 2: 
				i.item = null
				i.count = 1
				return
			else:
				i.count = i.count - 1
				return












func craft_check(item :Item):
	for i2 in craft_list:
		var craft_item = load("res://items/"+ str(i2) + ".tres")
		for i3 in craft_item.recipe:
			if item == i3:
				var preview_texture = TextureRect.new()
				preview_texture.texture = craft_item.texture
				
				var preview = Panel.new()
				preview.custom_minimum_size = Vector2(16, 16)
				preview.add_child(preview_texture)
				preview.connect("gui_input",craftSlotInput.bind(craft_item))
				craftGrid.add_child(preview)
				return

func craftSlotInput(e :InputEvent, craftItem :Item):
	if e.is_pressed():
		print("pressed")
		if canPressed:
			canPressed = false
			var haveCount = 0
			for slot in Slots:
				if craftItem.recipe.has(slot.item): haveCount += 1
			if haveCount == craftItem.recipe.size():
				for i in craftItem.recipe:
					removeItem(i)
				addItem(craftItem)
				return













# Called every frame. 'delta' is the elapsed time since the previous frame.











func _process(delta: float) -> void:
	if time1 > 1:
		canPressed = true
		time1 = 0
	time1 += delta

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("invertory_input"):
		inventoryGrid.visible = !inventoryGrid.visible
		craftGrid.visible = !craftGrid.visible
		$armor.visible = !$armor.visible
