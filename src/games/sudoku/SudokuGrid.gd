class_name SudokuGrid
extends GridContainer

# --- Сигналы ---
signal cell_clicked(row: int, col: int)

# --- Константы ---
const SIZE: int = 9

# --- Приватные переменные ---
var _cells: Array[Array] = []   # 9×9 SudokuCell
var _selected_row: int = -1
var _selected_col: int = -1


# --- Жизненный цикл ---

func _ready() -> void:
	columns = SIZE
	# Сетка сама тянется в layout и растягивает детей (у клеток SIZE_EXPAND_FILL).
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL

	for r in range(SIZE):
		var row_arr: Array[SudokuCell] = []
		for c in range(SIZE):
			var cell := SudokuCell.new()
			cell.clicked.connect(_on_cell_clicked)
			add_child(cell)
			row_arr.append(cell)
		_cells.append(row_arr)


# --- Публичные методы ---

func load_board(logic: SudokuLogic) -> void:
	_clear_selection()
	for r in range(SIZE):
		for c in range(SIZE):
			var value: int = logic.get_value(r, c)
			var initial: bool = logic.is_initial(r, c)
			_cells[r][c].setup(r, c, value, initial)
	_refresh_all_conflicts(logic)


func refresh_cell(logic: SudokuLogic, row: int, col: int) -> void:
	if not _in_bounds(row, col):
		return
	_cells[row][col].set_value(logic.get_value(row, col))
	_refresh_all_conflicts(logic)


func select_cell(row: int, col: int) -> void:
	if not _in_bounds(row, col):
		return
	if _selected_row == row and _selected_col == col:
		return
	if _selected_row >= 0 and _selected_col >= 0:
		_cells[_selected_row][_selected_col].set_selected(false)
	_selected_row = row
	_selected_col = col
	_cells[row][col].set_selected(true)


func get_selected_row() -> int:
	return _selected_row


func get_selected_col() -> int:
	return _selected_col


# --- Приватные методы ---

func _refresh_all_conflicts(logic: SudokuLogic) -> void:
	for r in range(SIZE):
		for c in range(SIZE):
			_cells[r][c].set_conflict(logic.has_conflict_at(r, c))


func _clear_selection() -> void:
	if _selected_row >= 0 and _selected_col >= 0:
		_cells[_selected_row][_selected_col].set_selected(false)
	_selected_row = -1
	_selected_col = -1


func _on_cell_clicked(row: int, col: int) -> void:
	select_cell(row, col)
	cell_clicked.emit(row, col)


func _in_bounds(row: int, col: int) -> bool:
	return row >= 0 and row < SIZE and col >= 0 and col < SIZE