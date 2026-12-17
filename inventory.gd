extends CanvasLayer
# Casino-styled Arcana collection. Passive cards stack; consumables occupy two quick-use slots.
const CATALOG = preload("res://arcana_catalog.gd")

var owned: Dictionary = {}
var consumables: Array[String] = []
var is_open := false
var hand: HBoxContainer
var screen: ColorRect
var grid: SubViewportContainer
var info: Label
var slot_labels: Array[Label] = []
var quickbar_labels: Array[Label] = []

func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS
	hand = HBoxContainer.new()
	hand.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hand.offset_top = -138
	hand.offset_bottom = -56
	hand.offset_right = -24
	hand.alignment = BoxContainer.ALIGNMENT_END
	hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hand.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(hand)
	var quickbar := HBoxContainer.new()
	quickbar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	quickbar.offset_left = 150
	quickbar.offset_top = -78
	quickbar.offset_bottom = -22
	quickbar.add_theme_constant_override("separation", 10)
	quickbar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(quickbar)
	for i in 2:
		var quick_label := make_label("%s  EMPTY" % ("Z" if i == 0 else "X"), 13, Color("#d6ad60"))
		quick_label.custom_minimum_size = Vector2(145, 44)
		quick_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		quick_label.add_theme_stylebox_override("normal", preload("res://run_manager.gd").plate(Color(0.03, 0.01, 0.02, 0.78), Color("#8c6a31"), 1, 6, 10, 4))
		quickbar.add_child(quick_label)
		quickbar_labels.append(quick_label)

	screen = ColorRect.new()
	screen.color = Color(0.025, 0.008, 0.018, 0.97)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.visible = false
	add_child(screen)
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.add_theme_constant_override("separation", 12)
	column.offset_left = 48
	column.offset_right = -48
	column.offset_top = 24
	column.offset_bottom = -24
	screen.add_child(column)
	column.add_child(make_label("THE HOUSE ARCHIVE  /  ARCANA COLLECTION", 26, Color("#f0d49b")))
	column.add_child(make_label("TAB TO CLOSE     •     HOVER TO INSPECT     •     Z / X TO USE CONSUMABLES", 12, Color("#c7a76e")))
	grid = preload("res://cards/card_view.gd").new()
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.custom_minimum_size.y = 330
	grid.hovered.connect(show_info)
	column.add_child(grid)
	var slot_row := HBoxContainer.new()
	slot_row.alignment = BoxContainer.ALIGNMENT_CENTER
	slot_row.add_theme_constant_override("separation", 28)
	column.add_child(slot_row)
	for i in 2:
		var slot := make_label("SLOT %d  [ %s ]  EMPTY" % [i + 1, "Z" if i == 0 else "X"], 16, Color("#d6ad60"))
		slot.custom_minimum_size.x = 280
		slot_row.add_child(slot)
		slot_labels.append(slot)
	info = make_label("Collect Arcana to build your run.", 16, Color("#f4e7ce"))
	info.custom_minimum_size.y = 66
	column.add_child(info)

func make_label(text_value: String, size: int, color: Color = Color("#f0d49b")) -> Label:
	var label := Label.new()
	label.text = text_value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("outline_size", 3)
	label.add_theme_color_override("font_outline_color", Color("#10070c"))
	return label

func refresh(cards: Dictionary, quick_slots: Array = []) -> void:
	owned = cards.duplicate()
	consumables.clear()
	for item in quick_slots:
		consumables.append(String(item))
	for child in hand.get_children():
		hand.remove_child(child)
		child.queue_free()
	for card_id in owned:
		var data: Dictionary = CATALOG.CARDS.get(card_id, {})
		if data.is_empty():
			continue
		var small := TextureRect.new()
		small.texture = CATALOG.texture_for(card_id)
		small.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		small.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		small.custom_minimum_size = Vector2(44, 72)
		small.modulate = Color.WHITE
		small.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var count := make_label("x%d" % int(owned[card_id]), 10, CATALOG.rarity_color(String(data.rarity)))
		count.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		count.offset_left = -28
		count.offset_top = -20
		count.offset_bottom = -2
		count.add_theme_font_size_override("font_size", 10)
		small.add_child(count)
		var frame := PanelContainer.new()
		var edge: Color = CATALOG.rarity_color(String(data.rarity))
		frame.add_theme_stylebox_override("panel", preload("res://run_manager.gd").plate(Color(0.03, 0.01, 0.02, 0.85), edge, 2, 5, 3, 3))
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_child(small)
		hand.add_child(frame)
	grid.show_cards(owned)
	for i in 2:
		var label := "EMPTY"
		if i < consumables.size():
			var id := consumables[i]
			label = String(CATALOG.CARDS[id].name)
		slot_labels[i].text = "SLOT %d  [ %s ]  %s" % [i + 1, "Z" if i == 0 else "X", label]
		quickbar_labels[i].text = "%s  %s" % ["Z" if i == 0 else "X", label]
	clear_info()

func show_info(card_id: String) -> void:
	if not CATALOG.CARDS.has(card_id):
		return
	var data: Dictionary = CATALOG.CARDS[card_id]
	var level := int(owned.get(card_id, 0))
	var level_text := "READY TO USE" if data.kind == "CONSUMABLE" else "LEVEL %d" % level
	info.text = "%s   •   %s   •   %s\n%s" % [data.name, data.rarity, level_text, data.desc]

func clear_info() -> void:
	if is_instance_valid(info):
		info.text = "SYNERGY: Own STRENGTH + THE CHARIOT for THE HOUSE'S FAVOR (+5% score).  |  Consumables: Z / X"

func set_open(value: bool) -> void:
	is_open = value
	screen.visible = value
	hand.visible = not value
	get_parent().floor_manager.visible = not value
	get_tree().call_group("high_roller", "set_visible", not value)
	get_tree().paused = value
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED
	clear_info()

func _input(event: InputEvent) -> void:
	var tab: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB
	if is_open and (tab or event.is_action_pressed("ui_cancel")):
		set_open(false)
		get_viewport().set_input_as_handled()
	elif tab and not get_tree().paused:
		set_open(true)
		get_viewport().set_input_as_handled()
