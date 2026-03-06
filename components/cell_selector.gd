extends Control

var selecting : bool = false
var drag_start : Vector2
var select_box: Rect2
@export var level_started : bool = false
@onready var puzzle_grid: PuzzleGrid = $"../Container/Control/NinePatchRect/ARContainer/PuzzleGrid"

func _input(e: InputEvent) -> void:
	if level_started:
		if e is InputEventMouseButton and \
			e.button_index == MOUSE_BUTTON_LEFT:
				if e.pressed:
					selecting = true
					drag_start = e.position
				if e.is_echo():
					selecting = false
					if drag_start.is_equal_approx(e.position):
						puzzle_grid.get_cell_from_position(e.position).toggle_track()
					update_selected_cells()
					queue_redraw()
				if e.is_released():
					selecting = false
					toggle_cells()
					queue_redraw()
		elif selecting and e is InputEventMouseMotion:
			var x_min = min(drag_start.x, e.position.x)
			var y_min = min(drag_start.y, e.position.y)
			select_box = Rect2(x_min, y_min,
				max(drag_start.x, e.position.x) - x_min,
				max(drag_start.y, e.position.y) - y_min)
			update_selected_cells()
			queue_redraw()
		
func _draw() -> void:
	if not selecting: return
	draw_rect(select_box, Color("8dcff733"))
	draw_rect(select_box, Color("69ebe889"), false, 2.0)

func update_selected_cells():
	for cell in get_tree().\
	get_nodes_in_group('selectable_cell'):
		if cell.is_in_selection_box(select_box):
			cell.select()
		else:
			cell.deselect()

func toggle_cells():
	for cell in get_tree().\
	get_nodes_in_group('selected_cells'):
		cell.toggle_track()
		cell.deselect()
			
