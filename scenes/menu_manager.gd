
extends Node

var game_started: bool = false
var menu_layer: CanvasLayer


const GOLD := Color(0.91, 0.68, 0.30)
const DARK_RED := Color(0.12, 0.015, 0.035)
const PANEL_RED := Color(0.16, 0.025, 0.045)
const TEXT_WHITE := Color(0.95, 0.89, 0.78)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	show_start_menu()


func show_start_menu() -> void:
	game_started = false
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	create_menu(
		"UP THE ANTE",
		"THE HOUSE ALWAYS WINS",
		[
			["START GAME", start_game],
			["QUIT GAME", quit_game]
		]
	)


func start_game() -> void:
	game_started = true
	clear_menu()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func pause_game() -> void:
	if not game_started:
		return

	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	create_menu(
		"GAME PAUSED",
		"YOUR TABLE IS WAITING",
		[
			["RESUME", resume_game],
			["RESTART", restart_game],
			["MAIN MENU", return_to_main_menu],
			["QUIT GAME", quit_game]
		]
	)


func resume_game() -> void:
	clear_menu()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func restart_game() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().reload_current_scene()


func return_to_main_menu() -> void:
	show_start_menu()


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo:
			if event.keycode == KEY_ESCAPE:
				if not game_started:
					return

				if get_tree().paused:
					resume_game()
				else:
					pause_game()

				get_viewport().set_input_as_handled()


func create_menu(
	heading: String,
	subtitle: String,
	buttons: Array
) -> void:

	clear_menu()

	menu_layer = CanvasLayer.new()
	menu_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	menu_layer.layer = 10
	add_child(menu_layer)

	# Background
	var background := ColorRect.new()
	background.color = Color(0.025, 0.005, 0.015, 0.96)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(background)

	# Decorative top and bottom gold lines
	add_decoration_line(0.08)
	add_decoration_line(0.92)

	# Casino card suit decorations
	add_suit("♦", Vector2(0.12, 0.18), 70)
	add_suit("♠", Vector2(0.88, 0.18), 70)
	add_suit("♣", Vector2(0.12, 0.82), 70)
	add_suit("♥", Vector2(0.88, 0.82), 70)

	# Center
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(center)

	# Main panel
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(460, 0)

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = PANEL_RED
	panel_style.border_color = GOLD
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(5)
	panel_style.set_content_margin_all(38)

	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 20)
	panel.add_child(layout)

	# Small top decoration
	var top_decoration := Label.new()
	top_decoration.text = "♦  ♠  ♦  ♠  ♦"
	top_decoration.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top_decoration.add_theme_font_size_override("font_size", 22)
	top_decoration.add_theme_color_override("font_color", GOLD)
	layout.add_child(top_decoration)

	# Title
	var title := Label.new()
	title.text = heading
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 43)
	title.add_theme_color_override("font_color", GOLD)
	layout.add_child(title)

	# Subtitle
	var description := Label.new()
	description.text = subtitle
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.add_theme_font_size_override("font_size", 13)
	description.add_theme_color_override("font_color", TEXT_WHITE)
	layout.add_child(description)

	# Divider
	var separator := HSeparator.new()
	separator.add_theme_color_override("separator", GOLD)
	layout.add_child(separator)

	# Buttons
	for button_data in buttons:
		var button := Button.new()
		button.text = button_data[0]
		button.custom_minimum_size = Vector2(0, 58)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		button.add_theme_font_size_override("font_size", 18)
		button.add_theme_color_override("font_color", TEXT_WHITE)
		button.add_theme_color_override("font_hover_color", GOLD)
		button.add_theme_color_override("font_pressed_color", GOLD)

		var normal_style := StyleBoxFlat.new()
		normal_style.bg_color = DARK_RED
		normal_style.border_color = GOLD
		normal_style.set_border_width_all(1)
		normal_style.set_corner_radius_all(3)

		var hover_style := StyleBoxFlat.new()
		hover_style.bg_color = Color(0.28, 0.035, 0.055)
		hover_style.border_color = GOLD
		hover_style.set_border_width_all(2)
		hover_style.set_corner_radius_all(3)

		var pressed_style := StyleBoxFlat.new()
		pressed_style.bg_color = Color(0.38, 0.055, 0.07)
		pressed_style.border_color = GOLD
		pressed_style.set_border_width_all(2)
		pressed_style.set_corner_radius_all(3)

		button.add_theme_stylebox_override("normal", normal_style)
		button.add_theme_stylebox_override("hover", hover_style)
		button.add_theme_stylebox_override("pressed", pressed_style)
		button.add_theme_stylebox_override("focus", hover_style)

		button.pressed.connect(button_data[1])
		layout.add_child(button)

	# Bottom decoration
	var bottom_decoration := Label.new()
	bottom_decoration.text = "THE HOUSE ALWAYS WINS"
	bottom_decoration.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bottom_decoration.add_theme_font_size_override("font_size", 11)
	bottom_decoration.add_theme_color_override("font_color", GOLD)
	layout.add_child(bottom_decoration)


func add_decoration_line(y_position: float) -> void:
	var line := ColorRect.new()
	line.color = GOLD
	line.anchor_left = 0.12
	line.anchor_right = 0.88
	line.anchor_top = y_position
	line.anchor_bottom = y_position
	line.offset_bottom = 2
	menu_layer.add_child(line)


func add_suit(symbol: String, screen_position: Vector2, font_size: int) -> void:
	var label := Label.new()
	label.text = symbol
	label.position = Vector2(
		get_viewport().get_visible_rect().size.x * screen_position.x,
		get_viewport().get_visible_rect().size.y * screen_position.y
	)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.65, 0.39, 0.19, 0.45))
	menu_layer.add_child(label)


func clear_menu() -> void:
	if is_instance_valid(menu_layer):
		menu_layer.queue_free()

	menu_layer = null


func quit_game() -> void:
	get_tree().quit()
