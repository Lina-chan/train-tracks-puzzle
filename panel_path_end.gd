extends GridContainer

var tile : PackedScene = preload("res://UI/side_tile.tscn")

func _ready() -> void:
	pass # Replace with function body.
	
func generate_hud(ncolumns, Bloc) -> void:
	self.columns = ncolumns
	
	for child in self.get_children():
		child.queue_free()
		
	for i in range(ncolumns):
		var new_tile: SideTile = tile.instantiate()
		if i == Bloc:
			new_tile.text = "B"
		else:
			new_tile.text = " "
		self.add_child(new_tile)
