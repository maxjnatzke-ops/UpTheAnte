
extends Node

# ============================================================
# UP THE ANTE - MENU MANAGER
# ============================================================

const GOLD := Color(0.91, 0.68, 0.30)
const BRIGHT_GOLD := Color(1.0, 0.82, 0.43)
const BURGUNDY := Color(0.30, 0.025, 0.075)
const DARK_RED := Color(0.12, 0.012, 0.035)
const BACKGROUND := Color(0.018, 0.016, 0.021)
const PANEL := Color(0.045, 0.025, 0.033)
const WHITE := Color(0.95, 0.91, 0.83)
const MUTED := Color(0.58, 0.52, 0.47)

const MENU_WIDTH := 520.0

var menu_layer: CanvasLayer
var menu_root: Control
var menu_content: VBoxContainer

var game_started := false
var current_menu := "main"
var previous_menu := "main"

var master_volume := 0.8
var music_volume := 0.65
var sfx_volume := 0.85
var mouse_sensitivity := 0.003

var entrance_tween: Tween

# Audio player for menu button hover sounds.
@onready var menu_hover_player: AudioStreamPlayer = $MenuHoverPlayer


# ============================================================
# INITIALIZATION
# ============================================================

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	Engine.set_meta("mouse_sensitivity", mouse_sensitivity)
	setup_audio_buses()
	menu_hover_player.bus = "SFX"
	apply_audio_settings()

	show_main_menu()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		# Settings can be opened from either the main menu or pause menu.
		# Always allow Escape to return to the menu that opened Settings.
		if current_menu == "settings":
			return_from_settings()
			get_viewport().set_input_as_handled()
		elif game_started:
			if current_menu == "pause":
				resume_game()
			else:
				pause_game()

			get_viewport().set_input_as_handled()


# ============================================================
# MAIN MENU
# ============================================================

func show_main_menu() -> void:
	game_started = false
	current_menu = "main"

	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	create_menu()

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 35
	menu_content.add_child(spacer)

	add_small_label("WELCOME TO THE HOUSE")
	add_title("UP THE ANTE")
	add_small_label("THE HOUSE ALWAYS WINS")

	add_spacing(55)

	add_menu_button("ENTER THE HOUSE", start_game, true)
	add_menu_button("SETTINGS", open_settings)
	add_menu_button("QUIT GAME", quit_game)

	add_spacing(45)

	add_footer("A GAME OF SKILL, RISK AND REWARD")

	animate_menu_in()


# ============================================================
# PAUSE MENU
# ============================================================

func pause_game() -> void:
	if not game_started:
		return

	current_menu = "pause"

	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	create_menu()

	add_small_label("THE HOUSE IS WAITING")
	add_title("GAME PAUSED")
	add_small_label("TAKE YOUR TIME")

	add_spacing(45)

	add_menu_button("RESUME", resume_game, true)
	add_menu_button("SETTINGS", open_settings)
	add_menu_button("MAIN MENU", return_to_main_menu)
	add_menu_button("QUIT GAME", quit_game)

	add_footer("UP THE ANTE  |  PAUSED")

	animate_menu_in()


# ============================================================
# SETTINGS MENU
# ============================================================

func open_settings() -> void:
	previous_menu = current_menu
	current_menu = "settings"

	create_menu()
	# Tighter spacing, centred vertically so every control stays on screen.
	menu_content.add_theme_constant_override("separation", 6)
	menu_content.offset_top = -280
	menu_content.offset_bottom = 280

	add_small_label("PERSONALIZE YOUR EXPERIENCE")
	add_title("SETTINGS")
	add_small_label("MAKE YOURSELF AT HOME")

	# Compact layout keeps every control, including BACK, on screen.
	add_spacing(16)

	add_setting_label("MASTER VOLUME")
	var volume_slider := create_slider(0.0, 1.0, master_volume)
	volume_slider.value_changed.connect(_on_volume_changed)
	menu_content.add_child(volume_slider)

	add_spacing(4)
	add_setting_label("MUSIC VOLUME")
	var music_slider := create_slider(0.0, 1.0, music_volume)
	music_slider.value_changed.connect(_on_music_volume_changed)
	menu_content.add_child(music_slider)

	add_spacing(4)
	add_setting_label("SOUND EFFECT VOLUME")
	var sfx_slider := create_slider(0.0, 1.0, sfx_volume)
	sfx_slider.value_changed.connect(_on_sfx_volume_changed)
	menu_content.add_child(sfx_slider)

	add_spacing(4)
	add_setting_label("MOUSE SENSITIVITY")
	var sensitivity_slider := create_slider(0.001, 0.01, mouse_sensitivity)
	sensitivity_slider.step = 0.0005
	sensitivity_slider.value_changed.connect(_on_sensitivity_changed)
	menu_content.add_child(sensitivity_slider)

	var third := CheckButton.new()
	third.text = "THIRD-PERSON CAMERA  (V)"
	var view := get_tree().get_first_node_in_group("view_mode")
	third.button_pressed = view.enabled
	third.toggled.connect(view.set_enabled)
	menu_content.add_child(third)

	add_menu_button("BACK", return_from_settings, true)

	add_footer("SETTINGS ARE APPLIED AUTOMATICALLY")

	animate_menu_in()


func return_from_settings() -> void:
	play_ui_sound(preload("res://Audio/menu_back.wav"))
	if previous_menu == "pause":
		pause_game()
	else:
		show_main_menu()


func setup_audio_buses() -> void:
	# Master already exists in every Godot project. Add dedicated buses
	# so music and effects can be adjusted independently.
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			var bus_index := AudioServer.bus_count
			AudioServer.add_bus(bus_index)
			AudioServer.set_bus_name(bus_index, bus_name)
			AudioServer.set_bus_send(bus_index, "Master")


func apply_audio_settings() -> void:
	set_bus_volume("Master", master_volume)
	set_bus_volume("Music", music_volume)
	set_bus_volume("SFX", sfx_volume)


func set_bus_volume(bus_name: String, value: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index < 0:
		return
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(value, 0.0001)))
	AudioServer.set_bus_mute(bus_index, value <= 0.001)


func _on_volume_changed(value: float) -> void:
	master_volume = value
	set_bus_volume("Master", value)


func _on_music_volume_changed(value: float) -> void:
	music_volume = value
	set_bus_volume("Music", value)


func _on_sfx_volume_changed(value: float) -> void:
	sfx_volume = value
	set_bus_volume("SFX", value)


func _on_sensitivity_changed(value: float) -> void:
	mouse_sensitivity = value
	Engine.set_meta("mouse_sensitivity", mouse_sensitivity)


# ============================================================
# GAME CONTROL
# ============================================================

func start_game() -> void:
	game_started = true
	current_menu = "game"

	clear_menu()

	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func resume_game() -> void:
	game_started = true
	current_menu = "game"

	clear_menu()

	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func restart_game() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	get_tree().reload_current_scene()


func return_to_main_menu() -> void:
	game_started = false
	show_main_menu()


func quit_game() -> void:
	get_tree().quit()


# ============================================================
# MENU CREATION
# ============================================================

func create_menu() -> void:
	clear_menu()

	menu_layer = CanvasLayer.new()
	menu_layer.layer = 10
	menu_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(menu_layer)

	menu_root = Control.new()
	menu_root.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)
	menu_layer.add_child(menu_root)

	create_background()

	# Main content layout

	menu_content = VBoxContainer.new()

	menu_content.set_anchors_preset(
		Control.PRESET_CENTER_LEFT
	)

	menu_content.position = Vector2(110, -300)
	menu_content.size = Vector2(MENU_WIDTH, 600)

	menu_content.add_theme_constant_override(
		"separation",
		13
	)

	menu_root.add_child(menu_content)


# ============================================================
# BACKGROUND
# ============================================================

func create_background() -> void:
	# Main background

	var background := ColorRect.new()
	background.color = BACKGROUND

	background.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	menu_root.add_child(background)

	# Burgundy atmosphere on the right

	var glow := ColorRect.new()
	glow.color = Color(0.19, 0.012, 0.045, 0.35)

	glow.anchor_left = 0.48
	glow.anchor_top = 0.0
	glow.anchor_right = 1.0
	glow.anchor_bottom = 1.0

	menu_root.add_child(glow)

	# Slowly breathing background glow

	var glow_tween := glow.create_tween()
	glow_tween.set_loops()

	glow_tween.tween_property(
		glow,
		"modulate:a",
		0.55,
		3.0
	)

	glow_tween.tween_property(
		glow,
		"modulate:a",
		0.85,
		3.0
	)

	# Subtle vertical divider

	var divider := ColorRect.new()
	divider.color = Color(0.91, 0.68, 0.30, 0.12)

	divider.anchor_left = 0.5
	divider.anchor_right = 0.5
	divider.anchor_top = 0.12
	divider.anchor_bottom = 0.88

	divider.offset_left = -1
	divider.offset_right = 1

	menu_root.add_child(divider)

	# Responsive gold frame

	add_responsive_frame()

	# Large centerpiece spade

	var decoration := Label.new()
	decoration.text = "♠"

	decoration.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	decoration.anchor_left = 0.60
	decoration.anchor_top = 0.20
	decoration.anchor_right = 1.0
	decoration.anchor_bottom = 0.72

	decoration.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	decoration.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	decoration.add_theme_font_size_override(
		"font_size",
		300
	)

	decoration.add_theme_color_override(
		"font_color",
		Color(0.75, 0.48, 0.20, 0.16)
	)

	menu_root.add_child(decoration)

	# Right-side slogan

	var right_text := Label.new()
	right_text.text = "THE HOUSE ALWAYS WINS"

	right_text.anchor_left = 0.58
	right_text.anchor_right = 0.98
	right_text.anchor_top = 0.73
	right_text.anchor_bottom = 0.85

	right_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	right_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	right_text.add_theme_font_size_override(
		"font_size",
		19
	)

	right_text.add_theme_color_override(
		"font_color",
		Color(0.91, 0.68, 0.30, 0.75)
	)

	menu_root.add_child(right_text)


func add_decoration_line(
	start: Vector2,
	finish: Vector2,
	color: Color
) -> void:
	var line := ColorRect.new()

	line.color = color
	line.position = start

	var difference := finish - start

	if absf(difference.x) > absf(difference.y):
		line.size = Vector2(difference.x, 2)
	else:
		line.size = Vector2(2, difference.y)

	menu_root.add_child(line)


# ============================================================
# TEXT ELEMENTS
# ============================================================

func add_title(text: String) -> void:
	var label := Label.new()

	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	label.add_theme_font_size_override(
		"font_size",
		68
	)

	label.add_theme_color_override(
		"font_color",
		GOLD
	)

	label.add_theme_color_override(
		"font_shadow_color",
		Color(0, 0, 0, 0.8)
	)

	label.add_theme_constant_override(
		"shadow_offset_x",
		3
	)

	label.add_theme_constant_override(
		"shadow_offset_y",
		4
	)

	menu_content.add_child(label)


func add_small_label(text: String) -> void:
	var label := Label.new()

	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	label.add_theme_font_size_override(
		"font_size",
		13
	)

	label.add_theme_color_override(
		"font_color",
		MUTED
	)

	menu_content.add_child(label)


func add_setting_label(text: String) -> void:
	var label := Label.new()

	label.text = text

	label.add_theme_font_size_override(
		"font_size",
		15
	)

	label.add_theme_color_override(
		"font_color",
		GOLD
	)

	menu_content.add_child(label)


func add_footer(text: String) -> void:
	add_spacing(25)

	var label := Label.new()
	label.text = text

	label.add_theme_font_size_override(
		"font_size",
		11
	)

	label.add_theme_color_override(
		"font_color",
		MUTED
	)

	menu_content.add_child(label)


func add_spacing(amount: float) -> void:
	var spacer := Control.new()
	spacer.custom_minimum_size.y = amount

	menu_content.add_child(spacer)


# ============================================================
# BUTTONS
# ============================================================

func add_menu_button(
	text: String,
	action: Callable,
	primary: bool = false
) -> void:
	var button := Button.new()

	button.text = text
	button.custom_minimum_size = Vector2(420, 58)

	button.alignment = HORIZONTAL_ALIGNMENT_LEFT

	button.add_theme_font_size_override(
		"font_size",
		17
	)

	button.add_theme_color_override(
		"font_color",
		GOLD
	)

	button.add_theme_color_override(
		"font_hover_color",
		BRIGHT_GOLD
	)

	button.add_theme_color_override(
		"font_pressed_color",
		WHITE
	)

	# Normal button appearance

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.035, 0.02, 0.025, 0.85)
	normal.border_color = Color(GOLD, 0.5)
	normal.set_border_width_all(1)

	normal.content_margin_left = 22
	normal.content_margin_right = 15

	normal.corner_radius_top_left = 2
	normal.corner_radius_top_right = 2
	normal.corner_radius_bottom_left = 2
	normal.corner_radius_bottom_right = 2

	# Hover appearance

	var hover := StyleBoxFlat.new()
	hover.bg_color = BURGUNDY
	hover.border_color = BRIGHT_GOLD
	hover.set_border_width_all(2)

	hover.content_margin_left = 30
	hover.content_margin_right = 15

	hover.corner_radius_top_left = 2
	hover.corner_radius_top_right = 2
	hover.corner_radius_bottom_left = 2
	hover.corner_radius_bottom_right = 2

	# Pressed appearance

	var pressed := StyleBoxFlat.new()
	pressed.bg_color = DARK_RED
	pressed.border_color = GOLD
	pressed.set_border_width_all(2)

	pressed.content_margin_left = 30
	pressed.content_margin_right = 15

	button.add_theme_stylebox_override(
		"normal",
		normal
	)

	button.add_theme_stylebox_override(
		"hover",
		hover
	)

	button.add_theme_stylebox_override(
		"pressed",
		pressed
	)

	button.add_theme_stylebox_override(
		"focus",
		hover
	)

	if primary:
		button.add_theme_color_override(
			"font_color",
			BRIGHT_GOLD
		)

	button.pressed.connect(action)
	if text != "BACK":
		button.pressed.connect(_on_menu_button_pressed)

	button.mouse_entered.connect(
		_on_button_hover.bind(button)
	)

	menu_content.add_child(button)


func _on_button_hover(button: Button) -> void:
	# Play the menu hover sound.
	if is_instance_valid(menu_hover_player) and menu_hover_player.stream != null:
		menu_hover_player.play()

	# Keep the existing button hover animation.
	var tween := create_tween()

	tween.tween_property(
		button,
		"modulate",
		Color(1.12, 1.12, 1.12, 1.0),
		0.12
	)

	button.mouse_exited.connect(
		_on_button_exit.bind(button),
		CONNECT_ONE_SHOT
	)


func _on_button_exit(button: Button) -> void:
	if is_instance_valid(button):
		var tween := create_tween()

		tween.tween_property(
			button,
			"modulate",
			Color.WHITE,
			0.12
		)


# ============================================================
# SLIDERS
# ============================================================

func create_slider(
	minimum: float,
	maximum: float,
	start_value: float
) -> HSlider:
	var slider := HSlider.new()

	slider.custom_minimum_size = Vector2(420, 22)

	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = 0.01
	slider.value = start_value

	slider.focus_mode = Control.FOCUS_ALL

	return slider


# ============================================================
# MENU ANIMATION
# ============================================================

func animate_menu_in() -> void:
	if not is_instance_valid(menu_root):
		return

	menu_root.modulate.a = 0.0

	entrance_tween = create_tween()

	entrance_tween.tween_property(
		menu_root,
		"modulate:a",
		1.0,
		0.55
	).set_trans(Tween.TRANS_CUBIC).set_ease(
		Tween.EASE_OUT
	)


# ============================================================
# CLEANUP
# ============================================================

func clear_menu() -> void:
	if is_instance_valid(menu_layer):
		menu_layer.queue_free()

	menu_layer = null
	menu_root = null
	menu_content = null


# ============================================================
# RESPONSIVE GOLD FRAME
# ============================================================

func add_responsive_frame() -> void:
	var margin := 35.0
	var thickness := 3.0

	var frame_color := GOLD

	# Top

	var top := ColorRect.new()
	top.color = frame_color

	top.anchor_left = 0.0
	top.anchor_right = 1.0

	top.offset_left = margin
	top.offset_right = -margin
	top.offset_top = margin
	top.offset_bottom = margin + thickness

	menu_root.add_child(top)

	# Bottom

	var bottom := ColorRect.new()
	bottom.color = frame_color

	bottom.anchor_left = 0.0
	bottom.anchor_right = 1.0
	bottom.anchor_top = 1.0

	bottom.offset_left = margin
	bottom.offset_right = -margin
	bottom.offset_top = -margin - thickness
	bottom.offset_bottom = -margin

	menu_root.add_child(bottom)

	# Left

	var left := ColorRect.new()
	left.color = frame_color

	left.anchor_top = 0.0
	left.anchor_bottom = 1.0

	left.offset_left = margin
	left.offset_right = margin + thickness
	left.offset_top = margin
	left.offset_bottom = -margin

	menu_root.add_child(left)

	# Right

	var right := ColorRect.new()
	right.color = frame_color

	right.anchor_left = 1.0
	right.anchor_top = 0.0
	right.anchor_bottom = 1.0

	right.offset_left = -margin - thickness
	right.offset_right = -margin
	right.offset_top = margin
	right.offset_bottom = -margin

	menu_root.add_child(right)


func _on_menu_button_pressed() -> void:
	play_ui_sound(preload("res://Audio/menu_select.wav"))

func play_ui_sound(stream: AudioStream) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = "SFX" if AudioServer.get_bus_index("SFX") >= 0 else "Master"
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
