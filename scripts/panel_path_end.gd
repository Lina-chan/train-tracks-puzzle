extends GridContainer

@export var tile : PackedScene

func _ready() -> void:
	pass 
	
func generate_hud(ncolumns, Bloc) -> void:
	self.columns = ncolumns
	
	for child in self.get_children():
		child.queue_free()
		
	for i in range(ncolumns):
		var new_tile: SideTile = tile.instantiate()
		if i == Bloc:
			new_tile.start_text = "B"
		else:
			new_tile.start_text = " "
		self.add_child(new_tile)
