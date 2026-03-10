extends GridContainer

@export var tile : PackedScene

var tiles: Array = []
var clues: Array[int] = []
var ntiles: int = 0

func _ready() -> void:
	pass 
	
func generate_hud(ncolumns, col_clues) -> void:
	ntiles = ncolumns
	tiles.resize(ntiles)
	self.columns = ntiles
	clues = col_clues
	
	for child in self.get_children():
		child.queue_free()
	
	for i in range(ntiles):
		var new_tile: SideTile = tile.instantiate()
		new_tile.start_text = str(col_clues[i])
		self.add_child(new_tile)
		tiles[i] = new_tile

func _on_constraints_updated(_row_colors: Array[Color], _col_colors: Array[Color]) -> void:
	for i in range(ntiles):
		tiles[i]._change_color(_col_colors[i])
