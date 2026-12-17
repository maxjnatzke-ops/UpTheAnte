extends CanvasLayer
# High Roller challenge: timed run, checkpoints on every platform, jackpot.

var path: Array = []
var player: CharacterBody3D
var label: Label
var running := false
var time := 0.0
var best := INF
var message_left := 0.0


func _ready() -> void:
	add_to_group("high_roller")
	label = Label.new()
	label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	label.offset_top = 175
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", Color("#6fe6ff"))
	label.add_theme_constant_override("outline_size", 6)
	add_child(label)


func _physics_process(delta: float) -> void:
	player = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var here := player.global_position
	message_left -= delta
	if here.x > -34.0:
		# Left the wing: cancel the run and respawn in the lobby again.
		running = false
		player.spawn_position = player.home_position
	elif player.is_on_floor():
		for i in path.size():
			var point: Vector3 = path[i]
			if Vector2(here.x - point.x, here.z - point.z).length() < 4.0 and absf(here.y - point.y) < 1.0:
				touch(i, point)
	if running:
		time += delta
		label.text = "HIGH ROLLER  %.1f s   (fall = back to last platform)" % time
	label.visible = running or message_left > 0.0


func touch(index: int, point: Vector3) -> void:
	player.spawn_position = point + Vector3.UP * 0.2
	if index == 0:
		running = true
		time = 0.0
	elif index == path.size() - 1 and running:
		running = false
		best = minf(best, time)
		var points := maxi(2000 - int(time) * 30, 500)
		get_tree().get_first_node_in_group("run_manager").target_destroyed(points)
		player.heal(5)
		message_left = 6.0
		label.text = "JACKPOT!  %.1f s  (best %.1f)  +5 chips" % [time, best]
