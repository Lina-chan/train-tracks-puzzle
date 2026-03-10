extends GridContainer

@export var tile : PackedScene

var tiles: Array = []
var clues: Array[int] = []
var ntiles: int = 0

func _ready() -> void:
	pass 
	
func generate_hud(nrows, row_clues) -> void:
	ntiles = nrows
	tiles.resize(ntiles)
	clues = row_clues
	
	
	for child in self.get_children():
		child.queue_free()
	
	for i in range(ntiles):
		var new_tile: SideTile = tile.instantiate()
		new_tile.start_text = str(row_clues[i])
		self.add_child(new_tile)
		tiles[i] = new_tile

func _on_constraints_updated(_row_colors: Array[Color], _col_colors: Array[Color]) -> void:
	for i in range(ntiles):
		tiles[i]._change_color(_row_colors[i])
