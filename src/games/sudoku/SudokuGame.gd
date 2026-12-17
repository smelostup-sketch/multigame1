extends Control

# --- Константы ---
const LEVEL_PATH: String = "res://data/sudoku/level_1.json"

# --- Onready-ссылки ---
@onready var grid: SudokuGrid = %Grid
@onready var numpad: SudokuNumpad = %Numpad
@onready var win_label: Label = %WinLabel

# --- Приватные переменные ---
var _logic: SudokuLogic


# --- Жизненный цикл ---

func _ready() -> void:
	_logic = SudokuLogic.new()
	win_label.visible = false

	var level: Dictionary = _load_level(LEVEL_PATH)
	if level.is_empty():
		return

	var puzzle: Array = level.get("puzzle", [])
	var solution: Array = level.get("solution", [])
	if puzzle.is_empty() or solution.is_empty():
		push_error("В уровне нет puzzle или solution")
		return

	if not _logic.load_level(puzzle, solution):
		push_error("Логика не приняла уровень")
		return

	grid.load_board(_logic)
	numpad.digit_pressed.connect(_on_digit_pressed)


# --- Обработка ввода с клавиатуры ---

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key: InputEventKey = event
	if not key.pressed or key.echo:
		return

	var digit: int = -1
	match key.keycode:
		KEY_1: digit = 1
		KEY_2: digit = 2
		KEY_3: digit = 3
		KEY_4: digit = 4
		KEY_5: digit = 5
		KEY_6: digit = 6
		KEY_7: digit = 7
		KEY_8: digit = 8
		KEY_9: digit = 9
		KEY_0, KEY_BACKSPACE, KEY_DELETE: digit = 0

	if digit >= 0:
		_on_digit_pressed(digit)
		get_viewport().set_input_as_handled()


# --- Приватные методы ---

func _on_digit_pressed(value: int) -> void:
	var row: int = grid.get_selected_row()
	var col: int = grid.get_selected_col()
	if row < 0 or col < 0:
		return

	_logic.try_place(row, col, value)
	grid.refresh_cell(_logic, row, col)
	win_label.visible = _logic.is_complete()


func _load_level(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("Файл не найден: " + path)
		return {}

	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Не удалось открыть файл: " + path)
		return {}

	var text: String = file.get_as_text()
	var json: JSON = JSON.new()
	var err: Error = json.parse(text)
	if err != OK:
		push_error("Ошибка парсинга JSON: " + json.get_error_message())
		return {}

	if not (json.data is Dictionary):
		push_error("Корень JSON — не словарь")
		return {}

	return json.data as Dictionary