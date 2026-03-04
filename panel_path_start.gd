extends GridContainer

var tile : PackedScene = preload("res://UI/side_tile.tscn")

func _ready() -> void:
	pass # Replace with function body.
	
func generate_hud(rows, Aloc) -> void:
	
	for child in self.get_children():
		child.queue_free()
		
	for i in range(rows):
		var new_tile: SideTile = tile.instantiate()
		if i == Aloc:
			new_tile.text = "A"
		else:
			new_tile.text = " "
		self.add_child(new_tile)
