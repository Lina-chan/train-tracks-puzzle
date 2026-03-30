class_name DataFrame
extends Resource
## Two-dimensional, size-mutable tabular data
##
## Based on Python's DataFrame classfrom pandas library:
##     [url]https://pandas.pydata.org/docs/reference/api/pandas.DataFrame.html[/url]
## Data structure also contains labels for columns which can be used to refernce the corresponding data.
## @experimental: This is a work-in-progress.

@export var data: Array #Array with row data.
@export var columns: PackedStringArray #Array with column labels

## Creates a new [DataFrame] with given column names and data. 
## [param _columns] should match the size of the arrays inside the main [param _data] array.
static func new_df(_columns : PackedStringArray = [], _data: Array = []) -> DataFrame:
	var _data_frame = DataFrame.new()
	_data_frame.data = _data
	_data_frame.columns = _columns
	return _data_frame

## Returns data from the [DataFrame] limited to the provided [param _column] packed into an [Array].
func get_column(_column : String) -> Array:
	assert(_column in columns)
	var _column_index : int = columns.find(_column)
	var _result : Array = []
	for row in data:
		_result.append(row[_column_index])
	return _result

## Returns data from the [DataFrame] limited to the provided row packed into an [Array].
## Row is referenced  by it's index.
func get_row(_row_index: int) -> Array:
	assert(_row_index < len(data))
	return data[_row_index]

## Returns data from the [DataFrame] with matching [param _row_index] and [param _col] index.
## Column can be referenced by it's name ([String]) or index ([int]).
func get_loc(_row_index : int, _col):
	assert(_row_index < len(data))
	assert(_col is String or _col is int)
	var _column_index : int
	if _col is String:
		assert(_col in columns)
		_column_index = columns.find(_col)
	if _col is int:
		assert(_col < len(columns))
		_column_index = _col
	return data[_row_index][_column_index]

## Allows to change data in the [DataFrame] by referencing [param _row_index] and [param _col] index and replacing hthetarget with [param value].
## Column can be referenced by it's name ([String]) or index ([int]).
func set_loc (value, _row_index : int, _col):
	assert(_row_index < len(data))
	assert(_col is String or _col is int)
	var _column_index : int
	if _col is String:
		assert(_col in columns)
		_column_index = columns.find(_col)
	if _col is int:
		assert(_col < len(columns))
		_column_index = _col
	data[_row_index][_column_index] = value

func add_row(_data: Array) -> void:
	assert(len(_data) == len(columns))
	data.append(_data)

func add_column(_data: Array, _col_name: String) -> void:
	assert(len(_data) == len(data))
	for i in range(len(_data)):
		data[i].append(_data[i])
	columns.append(_col_name)

func find(_value_to_search, _col) -> int:
	assert(_col is String or _col is int)
	var _column_index : int
	if _col is String:
		assert(_col in columns)
		_column_index = columns.find(_col)
	if _col is int:
		assert(_col < len(columns))
		_column_index = _col
	var _result : int
	_result = data.find_custom(_search_in_column.bind(_value_to_search,_column_index))
	return _result

func _search_in_column(_value,_value_to_search, _column_index) -> bool:
	var _value_to_compare = _value[_column_index]
	var _result = _value_to_compare == _value_to_search
	return _result


static func evaluate_columns(col1 : Array, operand: String, col2 : Array) -> Array:
	assert(len(col1) == len(col2))
	var expression = Expression.new()
	expression.parse("a %s b" % operand, ["a", "b"])
	
	var result : Array = []
	for i in range(len(col1)):
		result.append(
			expression.execute([col1[i], col2[i]])
		)
	return result
	
func sort_by(col_name : String, _desc : bool = false):
	assert(col_name in columns)
	var _col_index = columns.find(col_name)
	data.sort_custom(_compare_rows.bind(_col_index, _desc))

func _compare_rows(_row1 : Array, _row2 : Array, _i : int, _desc : bool) -> bool:
	var _result : bool 
	if _row1[_i] < _row2[_i]:
		_result = true
	else:
		_result = false
	if _desc:
		_result = !_result
	return _result
	
func _to_string():
	if len(data) == 0:
		return "<empty DataFrame>"
	var _result : String = " | ".join(columns) + "\n-----------------\n"
	for row in data:
		_result +=" | ".join(row) + "\n"
	return _result

func size() -> int:
	return len(data)
