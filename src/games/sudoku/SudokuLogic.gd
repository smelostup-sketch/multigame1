class_name SudokuLogic
extends RefCounted

# --- Сигналы ---
signal cell_changed(row: int, col: int, value: int)
signal conflicts_changed(cells: Array[Vector2i])
signal game_won()

# --- Константы ---
const SIZE: int = 9
const BLOCK: int = 3

# --- Приватные переменные ---
var _board: Array[Array] = []      # текущее состояние, 0 = пусто
var _solution: Array[Array] = []   # правильное решение
var _initial: Array[Array] = []    # изначальные цифры (нельзя менять)
var _was_won: bool = false         # чтобы game_won эмитился один раз


# --- Публичные методы ---

func load_level(puzzle: Array, solution: Array) -> bool:
	if not _is_valid_grid(puzzle) or not _is_valid_grid(solution):
		push_error("SudokuLogic.load_level: неверный размер (ожидается 9×9)")
		return false

	_board.clear()
	_solution.clear()
	_initial.clear()

	for r in range(SIZE):
		var board_row: Array[int] = []
		var solution_row: Array[int] = []
		var initial_row: Array[int] = []
		for c in range(SIZE):
			var v: int = int(puzzle[r][c])
			board_row.append(v)
			solution_row.append(int(solution[r][c]))
			initial_row.append(v)
		_board.append(board_row)
		_solution.append(solution_row)
		_initial.append(initial_row)

	_was_won = false
	return true


func get_value(row: int, col: int) -> int:
	if not _in_bounds(row, col):
		return 0
	return _board[row][col]


func is_initial(row: int, col: int) -> bool:
	if not _in_bounds(row, col):
		return false
	return _initial[row][col] != 0


func try_place(row: int, col: int, value: int) -> bool:
	if not _in_bounds(row, col):
		return false
	if _initial[row][col] != 0:
		return false
	if value < 0 or value > 9:
		return false

	_board[row][col] = value
	cell_changed.emit(row, col, value)

	if value == 0:
		_was_won = false
		_emit_conflicts()
		return true

	var conflict: bool = _has_conflict(row, col, value)
	_emit_conflicts()

	if not conflict and is_complete():
		if not _was_won:
			_was_won = true
			game_won.emit()
	else:
		_was_won = false

	return not conflict


func has_conflict_at(row: int, col: int) -> bool:
	if not _in_bounds(row, col):
		return false
	var v: int = _board[row][col]
	if v == 0:
		return false
	return _has_conflict(row, col, v)


func is_complete() -> bool:
	for r in range(SIZE):
		for c in range(SIZE):
			if _board[r][c] != _solution[r][c]:
				return false
	return true


func reset() -> void:
	for r in range(SIZE):
		for c in range(SIZE):
			_board[r][c] = _initial[r][c]
	_was_won = false
	_emit_conflicts()


# --- Приватные методы ---

func _has_conflict(row: int, col: int, value: int) -> bool:
	for c in range(SIZE):
		if c != col and _board[row][c] == value:
			return true
	for r in range(SIZE):
		if r != row and _board[r][col] == value:
			return true
	# В GDScript 4 int / int даёт int (целочисленное деление), поэтому корректно.
	var block_row: int = (row / BLOCK) * BLOCK
	var block_col: int = (col / BLOCK) * BLOCK
	for r in range(block_row, block_row + BLOCK):
		for c in range(block_col, block_col + BLOCK):
			if (r != row or c != col) and _board[r][c] == value:
				return true
	return false


func _emit_conflicts() -> void:
	var cells: Array[Vector2i] = []
	for r in range(SIZE):
		for c in range(SIZE):
			if has_conflict_at(r, c):
				cells.append(Vector2i(r, c))
	conflicts_changed.emit(cells)


func _is_valid_grid(grid: Array) -> bool:
	if grid.size() != SIZE:
		return false
	for row in grid:
		if not (row is Array) or row.size() != SIZE:
			return false
	return true


func _in_bounds(row: int, col: int) -> bool:
	return row >= 0 and row < SIZE and col >= 0 and col < SIZE