extends Node


@export var Items :Array[Item]


func add_item(item :Item):
	Items.append(item)
	
func remove_item(item :Item):
	Items.erase(item)
	

func has_item(item: Item):
	return Items.has(item)
