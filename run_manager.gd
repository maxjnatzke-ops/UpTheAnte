extends Node

const SAVE_PATH := "user://up_the_ante_progress.cfg"
const CARD_PICKUP_SOUND: AudioStream = preload("res://Audio/card_pickup.wav")
const ARCANA = preload("res://arcana_catalog.gd")

var ante: int = 1
var score: int = 0
var targets_destroyed: int = 0
var best_score: int = 0
var house_chips: int = 0
var jackpot_count: int = 0
var combo_count: int = 0
var combo_timer: float = 0.0
var passive_cards: Dictionary = {}
var consumable_slots: Array[String] = []
var reload_multiplier: float = 1.0
var overdrive_timer: float = 0.0
var eliminations_for_chips: int = 0
var eliminations_for_heal: int = 0

var damage_multiplier: float = 1.0
var movement_multiplier: float = 1.0
var score_bonus_multiplier: float = 1.0
var ante_difficulty_multiplier: float = 1.0

var hud_layer: CanvasLayer
var hud_panel: PanelContainer
var score_label: Label
var ante_label: Label
var jackpot_label: Label
var arcana_toast: Label
var chips_label: Label
var combo_bar: ProgressBar
var combo_label: Label
var hint_label: Label
var inventory: CanvasLayer
var floor_manager: CanvasLayer
var pickup_audio: AudioStreamPlayer
var audio_feedback: Node
var shop_screen: ColorRect
var shop_column: VBoxContainer
var shop_open := false
var upgrade_levels: Dictionary = {"damage": 0, "reload": 0, "magazine": 0, "reserve": 0}
const SHOP_UPGRADES := {
	"damage": {"name": "LOADED CHAMBER", "desc": "+8% weapon damage", "base_cost": 20, "max": 5},
	"reload": {"name": "QUICKDRAW MECHANISM", "desc": "8% faster reloads", "base_cost": 18, "max": 5},
	"magazine": {"name": "DEEP POCKETS", "desc": "+2 rounds per magazine", "base_cost": 24, "max": 4},
	"reserve": {"name": "ENDLESS HOUSE", "desc": "+12 reserve rounds per weapon", "base_cost": 16, "max": 5}
}


func _ready() -> void:
	add_to_group("run_manager")
	load_progress()
	create_hud()
	inventory = preload("res://inventory.gd").new()
	add_child(inventory)
	floor_manager = preload("res://floor_manager.gd").new()
	add_child(floor_manager)
	audio_feedback = preload("res://audio_feedback.gd").new()
	audio_feedback.name = "AudioFeedback"
	add_child(audio_feedback)
	pickup_audio = AudioStreamPlayer.new()
	pickup_audio.name = "CardPickupAudio"
	pickup_audio.stream = CARD_PICKUP_SOUND
	pickup_audio.bus = "SFX"
	add_child(pickup_audio)
	refresh_hud()
	refresh_inventory()
	print_card_art_report()


func _process(delta: float) -> void:
	if is_instance_valid(combo_bar):
		combo_bar.value = combo_timer
	if overdrive_timer > 0.0:
		overdrive_timer = maxf(overdrive_timer - delta, 0.0)
		if overdrive_timer == 0.0:
			recalculate_passives()
	if combo_timer > 0.0:
		combo_timer = maxf(combo_timer - delta, 0.0)
		if combo_timer <= 0.0:
			combo_count = 0
			refresh_hud()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F6:
			reload_card_art()
		if event.keycode == KEY_Z and not get_tree().paused:
			use_consumable(0)
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_X and not get_tree().paused:
			use_consumable(1)
			get_viewport().set_input_as_handled()
		if event.keycode == KEY_T and not shop_open:
			raise_ante()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_B and floor_manager != null and int(floor_manager.get("wave")) < 0 and not get_tree().paused and not inventory.is_open:
			open_shop()
			get_viewport().set_input_as_handled()


func raise_ante() -> void:
	ante += 1
	ante_difficulty_multiplier = 1.0 + (ante - 1) * 0.25
	refresh_hud()
	print("ANTE RAISED: ", ante, " | Reward multiplier: ", get_reward_multiplier())


func get_reward_multiplier() -> float:
	return (1.0 + (ante - 1) * 0.5) * score_bonus_multiplier


func target_destroyed(points: int = 100) -> void:
	targets_destroyed += 1
	eliminations_for_chips += 1
	eliminations_for_heal += 1
	if int(passive_cards.get("the_empress", 0)) > 0 and eliminations_for_chips >= 12:
		eliminations_for_chips = 0
		add_house_chips(int(passive_cards.the_empress))
	if int(passive_cards.get("the_devil", 0)) > 0 and eliminations_for_heal >= 6:
		eliminations_for_heal = 0
		get_tree().call_group("player", "heal", int(passive_cards.the_devil))
	combo_count += 1
	combo_timer = 3.0
	score += roundi(points * mini(combo_count, 5) * get_reward_multiplier())
	# Every eighth uninterrupted elimination triggers a small jackpot payout.
	if combo_count > 0 and combo_count % 8 == 0:
		jackpot_count += 1
		add_house_chips(5)
		score += 500 * ante
		get_tree().call_group("player", "heal", 5)
		if is_instance_valid(jackpot_label):
			play_sfx("jackpot", 1.0, 1.5)
			get_tree().call_group("player", "flash_screen", Color(1.0, 0.68, 0.12, 0.24))
			jackpot_label.text = "JACKPOT! +5 HOUSE CHIPS"
			jackpot_label.modulate.a = 1.0
			jackpot_label.scale = Vector2(0.72, 0.72)
			var jackpot_tween := create_tween()
			jackpot_tween.tween_property(jackpot_label, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			jackpot_tween.tween_interval(2.1)
			jackpot_tween.tween_property(jackpot_label, "modulate:a", 0.0, 0.35)
			get_tree().create_timer(2.8).timeout.connect(func():
				if is_instance_valid(jackpot_label):
					jackpot_label.modulate.a = 0.0
			)
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("play_reward_sound"):
		player.play_reward_sound()
	if score > best_score:
		best_score = score
		save_progress()
	refresh_hud()


func play_sfx(sound_id: String, pitch: float = 1.0, volume_db: float = 0.0) -> void:
	if is_instance_valid(audio_feedback):
		audio_feedback.play(sound_id, pitch, volume_db)


func add_house_chips(amount: int) -> void:
	house_chips += maxi(amount, 0)
	save_progress()
	refresh_hud()


func reset_run() -> void:
	floor_manager.abort()
	ante = 1
	ante_difficulty_multiplier = 1.0
	score = 0
	targets_destroyed = 0
	combo_count = 0
	combo_timer = 0.0
	passive_cards.clear()
	consumable_slots.clear()
	overdrive_timer = 0.0
	eliminations_for_chips = 0
	eliminations_for_heal = 0
	recalculate_passives()
	refresh_inventory()
	refresh_hud()


func collect_arcana(card_id: String) -> void:
	if not ARCANA.CARDS.has(card_id):
		push_warning("Unknown Arcana card: " + card_id)
		return
	var data: Dictionary = ARCANA.CARDS[card_id]
	if data.kind == "CONSUMABLE":
		if consumable_slots.size() >= 2:
			print("CONSUMABLE SLOTS FULL — use Z or X first")
			return
		consumable_slots.append(card_id)
	else:
		passive_cards[card_id] = int(passive_cards.get(card_id, 0)) + 1
	recalculate_passives()
	play_sfx("card", randf_range(0.96, 1.05), 0.0)
	if is_instance_valid(pickup_audio):
		pickup_audio.play()
	print("ARCANA ACQUIRED: ", data.name, " | ", data.rarity)
	show_arcana_toast("ACQUIRED  " + String(data.name), String(data.rarity))
	refresh_inventory()
	refresh_hud()

func refresh_inventory() -> void:
	if is_instance_valid(inventory):
		inventory.refresh(passive_cards, consumable_slots)

func use_consumable(slot_index: int) -> void:
	if slot_index < 0 or slot_index >= consumable_slots.size():
		return
	var card_id: String = consumable_slots[slot_index]
	var data: Dictionary = ARCANA.CARDS[card_id]
	match String(data.stat):
		"heal": get_tree().call_group("player", "heal", int(data.value))
		"overdrive":
			overdrive_timer = float(data.value)
			recalculate_passives()
		"chips_now": add_house_chips(int(data.value))
	consumable_slots.remove_at(slot_index)
	show_arcana_toast("USED  " + String(data.name), String(data.rarity))
	refresh_inventory()
	print("CONSUMABLE USED: ", data.name)

func recalculate_passives() -> void:
	damage_multiplier = 1.0 + float(passive_cards.get("strength", 0)) * 0.15 + float(passive_cards.get("death", 0)) * 0.25
	movement_multiplier = 1.0 + float(passive_cards.get("the_chariot", 0)) * 0.08
	score_bonus_multiplier = 1.0 + float(passive_cards.get("wheel_of_fortune", 0)) * 0.10 + float(passive_cards.get("the_sun", 0)) * 0.20
	reload_multiplier = 1.0 + float(passive_cards.get("the_magician", 0)) * 0.09
	var high_roller_level := int(passive_cards.get("the_world", 0))
	damage_multiplier += 0.20 * high_roller_level
	movement_multiplier += 0.10 * high_roller_level
	# Synergy: Strength + Chariot grants the House's Favor (+5% score).
	if int(passive_cards.get("strength", 0)) > 0 and int(passive_cards.get("the_chariot", 0)) > 0:
		score_bonus_multiplier += 0.05
	if overdrive_timer > 0.0:
		damage_multiplier *= 2.0

func card_display_name(card_id: String) -> String:
	var data: Dictionary = ARCANA.CARDS.get(card_id, {"name": card_id.to_upper()})
	return String(data.get("name", card_id.to_upper()))


func create_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.name = "RunHUD"
	hud_layer.layer = 4
	add_child(hud_layer)

	hud_panel = PanelContainer.new()
	hud_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	hud_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	hud_panel.offset_left = -330
	hud_panel.offset_right = -22
	hud_panel.offset_top = 20
	hud_panel.offset_bottom = 210
	hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.03, 0.01, 0.02, 0.82)
	panel_style.border_color = Color("#8c6a31")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(10)
	panel_style.content_margin_left = 16
	panel_style.content_margin_right = 16
	panel_style.content_margin_top = 10
	panel_style.content_margin_bottom = 10
	hud_panel.add_theme_stylebox_override("panel", panel_style)
	hud_layer.add_child(hud_panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	hud_panel.add_child(column)
	var top := HBoxContainer.new()
	column.add_child(top)
	var header := make_hud_label("THE HOUSE", 12)
	header.add_theme_color_override("font_color", Color("#9d8458"))
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(header)
	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override("panel", plate(Color("#5a1424"), Color("#e0b457"), 1, 4, 8, 1))
	top.add_child(badge)
	ante_label = make_hud_label("ANTE  I", 14)
	ante_label.add_theme_color_override("font_color", Color("#ffe3a1"))
	badge.add_child(ante_label)
	var caption := make_hud_label("SCORE", 11)
	caption.add_theme_color_override("font_color", Color("#9d8458"))
	column.add_child(caption)
	score_label = make_hud_label("0", 34)
	score_label.add_theme_color_override("font_color", Color("#ffd98a"))
	column.add_child(score_label)
	combo_bar = ProgressBar.new()
	combo_bar.max_value = 3.0
	combo_bar.show_percentage = false
	combo_bar.custom_minimum_size = Vector2(0, 5)
	combo_bar.add_theme_stylebox_override("background", plate(Color("#241418"), Color("#241418"), 0, 3, 0, 0))
	combo_bar.add_theme_stylebox_override("fill", plate(Color("#ff9d3c"), Color("#ff9d3c"), 0, 3, 0, 0))
	column.add_child(combo_bar)
	combo_label = make_hud_label("", 13)
	combo_label.add_theme_color_override("font_color", Color("#ffb454"))
	column.add_child(combo_label)
	chips_label = make_hud_label("0", 15)
	chips_label.add_theme_color_override("font_color", Color("#7fe0a0"))
	column.add_child(chips_label)
	hint_label = make_hud_label("T  raise ante     B  exchange     Tab  cards", 11)
	hint_label.add_theme_color_override("font_color", Color("#7d6a4a"))
	column.add_child(hint_label)
	jackpot_label = make_hud_label("✦ JACKPOT! +5 HOUSE CHIPS ✦", 17)
	jackpot_label.modulate.a = 0.0
	column.add_child(jackpot_label)

	var shop_layer := CanvasLayer.new()
	shop_layer.layer = 8
	shop_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(shop_layer)
	var keys := preload("res://shop_keys.gd").new()
	keys.manager = self
	shop_layer.add_child(keys)
	shop_screen = ColorRect.new()
	shop_screen.name = "HouseChipExchange"
	shop_screen.color = Color(0.018, 0.008, 0.018, 0.94)
	shop_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shop_screen.visible = false
	shop_screen.process_mode = Node.PROCESS_MODE_ALWAYS
	shop_screen.mouse_filter = Control.MOUSE_FILTER_STOP
	shop_layer.add_child(shop_screen)
	var shop_center := CenterContainer.new()
	shop_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shop_screen.add_child(shop_center)
	var shop_panel := PanelContainer.new()
	shop_panel.custom_minimum_size = Vector2(680, 560)
	var shop_style := StyleBoxFlat.new()
	shop_style.bg_color = Color("#211019")
	shop_style.border_color = Color("#d6a84f")
	shop_style.set_border_width_all(3)
	shop_style.set_corner_radius_all(12)
	shop_style.content_margin_left = 28
	shop_style.content_margin_right = 28
	shop_style.content_margin_top = 24
	shop_style.content_margin_bottom = 24
	shop_panel.add_theme_stylebox_override("panel", shop_style)
	shop_center.add_child(shop_panel)
	shop_column = VBoxContainer.new()
	shop_column.add_theme_constant_override("separation", 12)
	shop_panel.add_child(shop_column)
	arcana_toast = make_hud_label("", 23)
	arcana_toast.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	arcana_toast.offset_top = 215
	arcana_toast.offset_bottom = 255
	arcana_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	arcana_toast.modulate.a = 0.0
	arcana_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(arcana_toast)


func show_arcana_toast(message: String, rarity: String) -> void:
	if not is_instance_valid(arcana_toast):
		return
	arcana_toast.text = "✦  %s  •  %s  ✦" % [message, rarity]
	arcana_toast.add_theme_color_override("font_color", ARCANA.rarity_color(rarity))
	arcana_toast.modulate.a = 1.0
	arcana_toast.scale = Vector2(0.82, 0.82)
	var tween := create_tween()
	tween.tween_property(arcana_toast, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(1.25)
	tween.tween_property(arcana_toast, "modulate:a", 0.0, 0.45)


# Dark plate with a thin coloured edge, used across the HUD.
static func plate(fill: Color, edge: Color, border: int = 1, radius: int = 6, pad_x: int = 10, pad_y: int = 6) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(border)
	style.set_corner_radius_all(radius)
	style.content_margin_left = pad_x
	style.content_margin_right = pad_x
	style.content_margin_top = pad_y
	style.content_margin_bottom = pad_y
	return style


func make_hud_label(label_text: String, size: int) -> Label:
	var label := Label.new()
	label.text = label_text
	label.add_theme_color_override("font_color", Color("#f5dfb2"))
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label


func open_shop() -> void:
	if shop_open or shop_screen == null:
		return
	shop_open = true
	shop_screen.visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	rebuild_shop()


func close_shop() -> void:
	shop_open = false
	if is_instance_valid(shop_screen):
		shop_screen.visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func rebuild_shop() -> void:
	for child in shop_column.get_children():
		child.queue_free()
	var title := make_hud_label("THE HOUSE EXCHANGE", 30)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("#f4cf7a"))
	shop_column.add_child(title)
	var subtitle := make_hud_label("PERMANENT UPGRADES  •  YOUR CHIPS, YOUR CALL", 13)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shop_column.add_child(subtitle)
	var balance := make_hud_label("♜  HOUSE CHIPS: %d" % house_chips, 20)
	balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shop_column.add_child(balance)
	var rule := HSeparator.new()
	shop_column.add_child(rule)
	for upgrade_id in ["damage", "reload", "magazine", "reserve"]:
		var data: Dictionary = SHOP_UPGRADES[upgrade_id]
		var level := int(upgrade_levels.get(upgrade_id, 0))
		var cost := upgrade_cost(upgrade_id)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		shop_column.add_child(row)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(details)
		var name_label := make_hud_label("%s  •  LV %d/%d" % [data.name, level, data.max], 17)
		details.add_child(name_label)
		var desc := make_hud_label(data.desc, 13)
		desc.add_theme_color_override("font_color", Color("#c7b49a"))
		details.add_child(desc)
		var button := Button.new()
		button.custom_minimum_size = Vector2(170, 54)
		button.add_theme_font_size_override("font_size", 14)
		if level >= int(data.max):
			button.text = "MAXED OUT"
			button.disabled = true
		else:
			button.text = "BUY  •  %d CHIPS" % cost
			button.disabled = house_chips < cost
			button.pressed.connect(purchase_upgrade.bind(upgrade_id))
		row.add_child(button)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shop_column.add_child(spacer)
	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	shop_column.add_child(footer)
	var close_button := Button.new()
	close_button.text = "RETURN TO THE CASINO"
	close_button.custom_minimum_size = Vector2(310, 48)
	close_button.pressed.connect(close_shop)
	footer.add_child(close_button)
	var note := make_hud_label("Purchases persist between runs. Visit between floors.", 12)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shop_column.add_child(note)


func upgrade_cost(upgrade_id: String) -> int:
	var data: Dictionary = SHOP_UPGRADES[upgrade_id]
	var level := int(upgrade_levels.get(upgrade_id, 0))
	return int(data.base_cost * pow(1.55, level))


func purchase_upgrade(upgrade_id: String) -> void:
	if not SHOP_UPGRADES.has(upgrade_id):
		return
	var data: Dictionary = SHOP_UPGRADES[upgrade_id]
	var level := int(upgrade_levels.get(upgrade_id, 0))
	var cost := upgrade_cost(upgrade_id)
	if level >= int(data.max) or house_chips < cost:
		return
	house_chips -= cost
	upgrade_levels[upgrade_id] = level + 1
	save_progress()
	get_tree().call_group("weapon", "apply_permanent_upgrades")
	refresh_hud()
	rebuild_shop()


func roman_numeral(value: int) -> String:
	if value <= 0:
		return str(value)
	var remaining := value
	var result := ""
	var values := [1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1]
	var symbols := ["M", "CM", "D", "CD", "C", "XC", "L", "XL", "X", "IX", "V", "IV", "I"]
	for i in range(values.size()):
		while remaining >= values[i]:
			result += symbols[i]
			remaining -= values[i]
	return result


func load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		best_score = int(config.get_value("progress", "best_score", 0))
		house_chips = int(config.get_value("progress", "house_chips", 0))
		jackpot_count = int(config.get_value("progress", "jackpot_count", 0))
		upgrade_levels = config.get_value("progress", "upgrade_levels", upgrade_levels)


func save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "best_score", best_score)
	config.set_value("progress", "house_chips", house_chips)
	config.set_value("progress", "jackpot_count", jackpot_count)
	config.set_value("progress", "upgrade_levels", upgrade_levels)
	config.save(SAVE_PATH)


# Refresh the persistent run HUD. This method is called whenever score,
# Ante, combo, or House Chip values change.
# Artists: drop new images in user://cards/<family>/ and press F6.
func reload_card_art() -> void:
	preload("res://card_art.gd").clear_cache()
	refresh_inventory()
	print_card_art_report()


func print_card_art_report() -> void:
	var counts := {"custom": 0, "project": 0, "placeholder": 0}
	for id in ARCANA.CARDS:
		counts[preload("res://card_art.gd").source_of(id, ARCANA.family_of(id))] += 1
	print("CARD ART: %d custom, %d project, %d placeholder" % [counts.custom, counts.project, counts.placeholder])


func refresh_hud() -> void:
	if is_instance_valid(score_label):
		score_label.text = thousands(score)
	if is_instance_valid(ante_label):
		ante_label.text = "ANTE  %s" % roman_numeral(ante)
	if is_instance_valid(chips_label):
		chips_label.text = "♜  %s house chips" % thousands(house_chips)
	if is_instance_valid(combo_label):
		combo_label.text = "COMBO  x%d" % mini(combo_count, 5) if combo_count > 1 else ""


func thousands(value: int) -> String:
	var digits := str(absi(value))
	var out := ""
	for i in digits.length():
		if i > 0 and (digits.length() - i) % 3 == 0:
			out += ","
		out += digits[i]
	return ("-" if value < 0 else "") + out
