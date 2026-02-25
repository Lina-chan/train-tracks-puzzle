extends Sprite2D

@export var spriteFoldersLocation:= 'res://assets'

#Loads an empty tile when created
func _ready() -> void:
	var path = ''.join([spriteFoldersLocation,'/','empty','.png'])
	self.set_texture(load(path))

#Loads target tile when asked
func setTile(TileName):
	var path = ''.join([spriteFoldersLocation,'/',TileName,'.png'])
	self.set_texture(load(path))
