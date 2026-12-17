class_name SudokuCell
extends Panel

# --- Сигналы ---
signal clicked(row: int, col: int)

# --- Константы ---
const COLOR_INITIAL: Color = Color.BLACK
const COLOR_USER: Color = Color(0.1, 0.4, 0.8)
const COLOR_BG_DEFAULT: Color = Color.WHITE
const COLOR_BG_SELECTED: Color = Color(0.75, 0.88, 1.0)
const COLOR_BG_CONFLICT: Color = Color(1.0, 0.75, 0.75)
const FONT_SIZE: int = 56

# --- Публичные переменные ---
var row: int = 0
var col: int = 0
var is_initial: bool = false

# --- Приватные переменные ---
var _label: Label
var _is_selected: bool = false
var _is_conflict: bool = false
var _style: StyleBoxFlat

# --- Жизненный цикл ---

func _ready() -> void:
	# Клики по клетке должны доходить до Panel, а не съедаться детьми.
	mouse_filter = Control.MOUSE_FILTER_STOP

	# Растягивание в GridContainer (это и есть фикс «плывущего масштаба»).
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL

	# Единый StyleBoxFlat, который переиспользуется — не создаём новый на каждый set_*.
	_style = StyleBoxFlat.new()
	_style.set_corner_radius_all(0)

	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.set_anchors_preset(PRESET_FULL_RECT)
	_label.add_theme_font_size_override("font_size", FONT_SIZE)
	# Label не перехватывает клики — иначе gui_input на Panel не сработает.
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)

	_update_style()

	gui_input.connect(_on_gui_input)


# --- Публичные методы ---

func setup(cell_row: int, cell_col: int, value: int, initial: bool) -> void:
	row = cell_row
	col = cell_col
	is_initial = initial
	set_value(value)


func set_value(value: int) -> void:
	if _label == null:
		return
	_label.text = "" if value == 0 else str(value)
	if is_initial:
		_label.add_theme_color_override("font_color", COLOR_INITIAL)
	else:
		_label.add_theme_color_override("font_color", COLOR_USER)


func set_selected(selected: bool) -> void:
	if _is_selected == selected:
		return
	_is_selected = selected
	_update_style()


func set_conflict(conflict: bool) -> void:
	if _is_conflict == conflict:
		return
	_is_conflict = conflict
	_update_style()


# --- Приватные методы ---

func _update_style() -> void:
	if _style == null:
		return

	if _is_conflict:
		_style.bg_color = COLOR_BG_CONFLICT
	elif _is_selected:
		_style.bg_color = COLOR_BG_SELECTED
	else:
		_style.bg_color = COLOR_BG_DEFAULT

	_apply_borders(_style)
	add_theme_stylebox_override("panel", _style)


func _apply_borders(style: StyleBoxFlat) -> void:
	style.border_color = Color(0.2, 0.2, 0.2)
	style.border_width_left = 3 if (col % 3 == 0) else 1
	style.border_width_top = 3 if (row % 3 == 0) else 1
	style.border_width_right = 3 if (col == 8) else 1
	style.border_width_bottom = 3 if (row == 8) else 1


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			clicked.emit(row, col)
			accept_event()