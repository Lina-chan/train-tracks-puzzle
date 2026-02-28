extends GridContainer

var tile : PackedScene = preload("res://side_tile.tscn")

var tiles: Array = []
var clues: Array[int] = []
var ntiles: int = 0

func _ready() -> void:
	pass # Replace with function body.
	
func generate_hud(ncolumns, col_clues) -> void:
	ntiles = ncolumns
	tiles.resize(ntiles)
	self.columns = ntiles
	clues = col_clues
	
	for child in self.get_children():
		child.queue_free()
	
	for i in range(ntiles):
		var new_tile: SideTile = tile.instantiate()
		new_tile.text = str(col_clues[i])
		self.add_child(new_tile)
		tiles[i] = new_tile

func _on_constraints_updated(_row_counts: Array[Dictionary], _col_counts: Array[Dictionary]) -> void:
	for i in range(ntiles):
		var current_tile = tiles[i]
		var col_count =  _col_counts[i]
		if col_count["sum"] > ntiles:
			current_tile._change_color("red")
		else:
			if col_count["tracks"] == clues[i]:
				current_tile._change_color("green")
			else:
				current_tile._change_color("300521")
