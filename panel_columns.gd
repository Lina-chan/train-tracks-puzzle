extends GridContainer

var tile : PackedScene = preload("res://side_tile.tscn")

var tiles: Array = []

func _ready() -> void:
	pass # Replace with function body.
	
func generate_hud(ncolumns, col_clues) -> void:
	tiles.resize(ncolumns)
	self.columns = ncolumns
	for child in self.get_children():
		child.queue_free()
	
	for i in range(ncolumns):
		var new_tile: SideTile = tile.instantiate()
		new_tile.text = str(col_clues[i])
		self.add_child(new_tile)
		tiles[i] = new_tile


func _on_constraints_updated(_row_counts: Array[Dictionary], _col_counts: Array[Dictionary]) -> void:
	pass # Replace with function body.
