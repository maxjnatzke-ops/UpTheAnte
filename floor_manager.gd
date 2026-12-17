extends CanvasLayer
# Floor 1: press F to start. Three waves, then the Pit Boss.

const WAVES := [
	["security", "security", "security", "bouncer"],
	["security", "security", "dealer", "dealer", "bouncer"],
	["slot", "dealer", "dealer", "security", "security"],
	["elite", "security", "dealer"]
]

var wave: int = -1
var pause_left: float = 0.0
var banner: Label
var chooser: HBoxContainer
var backdrop: ColorRect
var fade_left: float = INF
var modifier: String = ""

# Each room rolls one of these once the Ante is above 1.
const MODIFIERS := ["DOUBLE TROUBLE", "HOUSE ADVANTAGE", "GOLDEN RUSH", "LAST CALL"]
const ARCANA = preload("res://arcana_catalog.gd")


func _ready() -> void:
	banner = Label.new()
	banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE)
	banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	banner.offset_top = 128
	banner.add_theme_stylebox_override("normal", preload("res://run_manager.gd").plate(Color(0.03, 0.01, 0.02, 0.72), Color("#8c6a31"), 1, 18, 22, 6))
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.add_theme_font_size_override("font_size", 22)
	banner.add_theme_color_override("font_color", Color("#f0d49b"))
	banner.add_theme_constant_override("outline_size", 6)
	banner.text = "Go north to the Gaming Floor and press F"
	add_child(banner)
	layer = 6
	backdrop = ColorRect.new()
	backdrop.color = Color(0.05, 0.012, 0.025, 0.97)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.visible = false
	add_child(backdrop)
	var title := Label.new()
	title.text = "CHOOSE YOUR REWARD"
	title.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	title.offset_top = 90
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color("#f0d49b"))
	backdrop.add_child(title)
	chooser = HBoxContainer.new()
	chooser.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	chooser.grow_horizontal = Control.GROW_DIRECTION_BOTH
	chooser.grow_vertical = Control.GROW_DIRECTION_BOTH
	chooser.add_theme_constant_override("separation", 24)
	chooser.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(chooser)


# Reward room: pick one before the next room opens.
func offer_rewards() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	backdrop.visible = true
	var ids: Array = ARCANA.CARDS.keys()
	if get_parent().consumable_slots.size() >= 2:
		ids = ids.filter(func(id): return ARCANA.CARDS[id].kind != "CONSUMABLE")
	ids.shuffle()
	for choice in ids.slice(0, 3):
		var data: Dictionary = ARCANA.CARDS[choice]
		var button := Button.new()
		button.text = "%s\n%s  •  %s\n\n%s" % [data.name, data.rarity, data.kind, data.desc]
		button.custom_minimum_size = Vector2(260, 330)
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.clip_text = true
		button.add_theme_font_size_override("font_size", 16)
		button.add_theme_color_override("font_color", Color("#f4e7ce"))
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#24111b")
		style.border_color = ARCANA.rarity_color(String(data.rarity))
		style.set_border_width_all(3)
		style.set_corner_radius_all(10)
		style.content_margin_left = 14
		style.content_margin_right = 14
		style.content_margin_top = 14
		style.content_margin_bottom = 14
		button.add_theme_stylebox_override("normal", style)
		button.add_theme_stylebox_override("hover", style)
		button.add_theme_stylebox_override("pressed", style)
		button.icon = ARCANA.texture_for(choice)
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.scale = Vector2(0.88, 0.88)
		button.pressed.connect(take_reward.bind(choice))
		button.mouse_entered.connect(func(): button.scale = Vector2(1.04, 1.04))
		button.mouse_exited.connect(func(): button.scale = Vector2.ONE)
		chooser.add_child(button)
		var entrance := button.create_tween()
		entrance.tween_interval(0.08 * chooser.get_child_count())
		entrance.tween_property(button, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func take_reward(choice: String) -> void:
	backdrop.visible = false
	for button in chooser.get_children():
		button.queue_free()
	get_parent().collect_arcana(choice)
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _input(event: InputEvent) -> void:
	if chooser.get_child_count() > 0 and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F and wave < 0:
		var player := get_tree().get_first_node_in_group("player") as Node3D
		if player.global_position.z > -34.0:
			fade_left = 4.0
			banner.text = "Go north to the Gaming Floor and press F"
			return
		get_tree().call_group("level", "set_locked", true)
		wave = 0
		pause_left = 3.0


func _process(delta: float) -> void:
	if wave < 0:
		# End-of-floor messages fade away after a few seconds.
		fade_left -= delta
		banner.modulate.a = clampf(fade_left, 0.0, 1.0)
		return
	banner.modulate.a = 1.0
	var alive := get_tree().get_nodes_in_group("enemies").size()
	if pause_left > 0.0:
		pause_left -= delta
		banner.text = "The House is watching... Room %d starts in %d" % [wave + 1, ceili(pause_left)]
		if pause_left <= 0.0:
			spawn_wave()
	elif alive > 0:
		banner.text = "ROOM %d / %d   enemies: %d   %s" % [wave + 1, WAVES.size(), alive, modifier]
	elif wave + 1 < WAVES.size():
		wave += 1
		pause_left = 4.0
		if modifier != "LAST CALL":
			get_tree().call_group("player", "heal", 4)
		offer_rewards()
	else:
		wave = -1
		get_tree().call_group("level", "set_locked", false)
		get_parent().target_destroyed(1000)
		get_parent().add_house_chips(15 + roundi(3 * int(get_parent().passive_cards.get("the_sun", 0))))
		get_tree().call_group("player", "heal", 20)
		fade_left = 6.0
		banner.text = "FLOOR CLEARED. Press T to raise the Ante, F to play again."


func spawn_wave() -> void:
	get_tree().call_group("weapon", "refill")
	var list: Array = WAVES[wave].duplicate()
	modifier = MODIFIERS.pick_random() if get_parent().ante > 1 else ""
	if modifier == "DOUBLE TROUBLE":
		list.append_array(["security", "dealer"])
	# Middle rooms vary from run to run.
	if wave == 1 or wave == 2:
		list[0] = ["security", "dealer", "slot", "bouncer"].pick_random()
	for i in list.size():
		var enemy := preload("res://enemy.gd").new()
		enemy.type = list[i]
		enemy.power = get_parent().ante_difficulty_multiplier * (1.35 if modifier == "HOUSE ADVANTAGE" else 1.0)
		enemy.bonus = 2 if modifier in ["GOLDEN RUSH", "LAST CALL"] else 1
		var angle := TAU * i / list.size()
		enemy.position = Vector3(cos(angle) * 30.0, 1.0, -76.0 + sin(angle) * 30.0)
		get_tree().current_scene.add_child(enemy)


func abort() -> void:
	get_tree().call_group("level", "set_locked", false)
	wave = -1
	get_tree().call_group("enemies", "queue_free")
	get_tree().call_group("enemy_shots", "queue_free")
	fade_left = 6.0
	banner.text = "BUST. The House wins. Press F to try again."
