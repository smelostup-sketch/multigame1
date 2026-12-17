class_name SudokuLogic
extends RefCounted

# Состояние доски: 0 = пусто
var _board: Array[Array] = []
# Правильное решение
var _solution: Array[Array] = []
# Изначальные цифры (нельзя менять)
var _initial: Array[Array] = []


# Загрузка уровня из распарсенного JSON
func load_level(data: Dictionary) -> void:
	_board.clear()
	_solution.clear()
	_initial.clear()

	var puzzle_raw: Array = data["puzzle"]
	var solution_raw: Array = data["solution"]

	for row_idx in range(9):
		var board_row: Array[int] = []
		var solution_row: Array[int] = []
		var initial_row: Array[int] = []
		for col_idx in range(9):
			var value: int = int(puzzle_raw[row_idx][col_idx])
			board_row.append(value)
			solution_row.append(int(solution_raw[row_idx][col_idx]))
			initial_row.append(value)
		_board.append(board_row)
		_solution.append(solution_row)
		_initial.append(initial_row)


# Получить значение клетки
func get_value(row: int, col: int) -> int:
	return _board[row][col]


# Является ли клетка изначальной (неизменяемой)
func is_initial(row: int, col: int) -> bool:
	return _initial[row][col] != 0


# Попытаться поставить цифру.
# value == 0 — очистка клетки.
# Возвращает true, если ход валиден (нет конфликта).
func try_place(row: int, col: int, value: int) -> bool:
	if _initial[row][col] != 0:
		return false

	if value == 0:
		_board[row][col] = 0
		return true

	if _has_conflict(row, col, value):
		_board[row][col] = value  # всё равно ставим, чтобы показать конфликт
		return false

	_board[row][col] = value
	return true


# Есть ли конфликт при установке value в (row, col)
func _has_conflict(row: int, col: int, value: int) -> bool:
	# Проверка строки
	for c in range(9):
		if c != col and _board[row][c] == value:
			return true
	# Проверка столбца
	for r in range(9):
		if r != row and _board[r][col] == value:
			return true
	# Проверка блока 3x3
	var block_row: int = (row / 3) * 3
	var block_col: int = (col / 3) * 3
	for r in range(block_row, block_row + 3):
		for c in range(block_col, block_col + 3):
			if (r != row or c != col) and _board[r][c] == value:
				return true
	return false


# Есть ли конфликт в конкретной клетке (для подсветки)
func has_conflict_at(row: int, col: int) -> bool:
	var value: int = _board[row][col]
	if value == 0:
		return false
	return _has_conflict(row, col, value)


# Проверка победы: все клетки совпадают с решением
func is_complete() -> bool:
	for r in range(9):
		for c in range(9):
			if _board[r][c] != _solution[r][c]:
				return false
	return true
