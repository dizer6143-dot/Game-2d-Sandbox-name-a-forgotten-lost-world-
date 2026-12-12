extends Resource


class_name Item

@export var ItemName :String
@export var texture :Texture2D
@export var maxItem :int = 1

@export_enum("Tools","Material","Food","Helmet","Chestplate","Boots")
var type = "Material"

@export var recipe :Array[Item]
