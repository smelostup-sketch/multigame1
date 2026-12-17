class_name SudokuNumpad
extends HBoxContainer

# --- Сигналы ---
signal digit_pressed(value: int)   # 1-9 — цифры, 0 — очистка

# --- Константы ---
const CLEAR_SYMBOL: String = "✕"
const FONT_SIZE: int = 40
const MIN_BUTTON_SIZE: Vector2 = Vector2(40, 40)

# --- Приватные переменные ---
var _buttons: Array[Button] = []   # 1-9, потом CLEAR (индекс 9)


# --- Жизненный цикл ---

func _ready() -> void:
	# Контейнер тянется в layout.
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL

	for i in range(1, 10):
		_create_button(str(i), i)
	_create_button(CLEAR_SYMBOL, 0)


# --- Публичные методы ---

func set_digit_enabled(digit: int, enabled: bool) -> void:
	# Задел на будущее: дизейблить цифру, когда она использована 9 раз.
	# Сегодня не вызывается, но пусть будет — пригодится через день.
	if digit < 0 or digit > 9:
		return
	_buttons[digit].disabled = not enabled


# --- Приватные методы ---

func _create_button(text: String, value: int) -> void:
	var btn := Button.new()
	btn.text = text
	# Минимальный размер — небольшой, чтобы влезло на телефоне.
	# Реальный размер определяется SIZE_EXPAND_FILL ниже.
	btn.custom_minimum_size = MIN_BUTTON_SIZE
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	btn.add_theme_font_size_override("font_size", FONT_SIZE)
	# TODO: заменить на theme_type_variation, когда появится тема.
	btn.pressed.connect(_on_button_pressed.bind(value))
	add_child(btn)
	_buttons.append(btn)


func _on_button_pressed(value: int) -> void:
	digit_pressed.emit(value)