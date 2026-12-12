extends Panel


class_name Slot

@onready var texture_rect = $TextureRect
@export_enum("inv","Helmet","Chestplate","Boots")
var slot_type = "inv"

@export var item :Item = null:
	set(value):
		item = value
		
		if value != null:
			$TextureRect.texture = value.texture
		else:
			$TextureRect.texture = null
			
@export var count :int = 1:
	set(value):
		count = value
		print(value)
		if value != null:
			if value > 1:
				$Label.show()
			else:
				$Label.hide()
			$Label.text = str(value)
		else:
			$Label.hide()
			$Label.text = "1"

func get_preview():
	var preview_texture = TextureRect.new()
	preview_texture.texture = texture_rect.texture
	
	var preview = Control.new()
	preview.add_child(preview_texture)
	
	return preview
	
	
func _get_drag_data(at_position: Vector2) -> Variant:
		set_drag_preview(get_preview())
		return self
		
func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	if data.item.type == slot_type:
		return data is Slot
	elif (slot_type == "inv" and data.slot_type == "inv") or (data.slot_type != "inv" and !item and slot_type == "inv"):
		return data is Slot
	else:
		return false
	
func _drop_data(at_position: Vector2, data: Variant) -> void:
	var tempItem = item
	var tempCount = count
	item = data.item
	count = data.count
	data.item = tempItem
	data.count = tempCount
