extends GridContainer

var tile : PackedScene = preload("res://side_tile.tscn")

func _ready() -> void:
	pass # Replace with function body.
	
func generate_hud(rows, row_clues) -> void:
	for child in self.get_children():
		child.queue_free()
	
	for i in range(rows):
		var new_tile: SideTile = tile.instantiate()
		new_tile.text = str(row_clues[i])
		self.add_child(new_tile)
