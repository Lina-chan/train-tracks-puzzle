extends GridContainer

@export var tile : PackedScene

func _ready() -> void:
	pass 
	
func generate_hud(rows, Aloc) -> void:
	
	for child in self.get_children():
		child.queue_free()
		
	for i in range(rows):
		var new_tile: SideTile = tile.instantiate()
		if i == Aloc:
			new_tile.start_text = "A"
		else:
			new_tile.start_text = " "
		self.add_child(new_tile)
