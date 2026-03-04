extends GridContainer

var tile : PackedScene = preload("res://UI/side_tile.tscn")

var tiles: Array = []
var clues: Array[int] = []
var ntiles: int = 0

func _ready() -> void:
	pass # Replace with function body.
	
func generate_hud(nrows, row_clues) -> void:
	ntiles = nrows
	tiles.resize(ntiles)
	clues = row_clues
	
	
	for child in self.get_children():
		child.queue_free()
	
	for i in range(ntiles):
		var new_tile: SideTile = tile.instantiate()
		new_tile.text = str(row_clues[i])
		self.add_child(new_tile)
		tiles[i] = new_tile

func _on_constraints_updated(_row_counts: Array[String], _col_counts: Array[String]) -> void:
	for i in range(ntiles):
		tiles[i]._change_color(_row_counts[i])
