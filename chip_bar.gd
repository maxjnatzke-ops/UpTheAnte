extends Control
# Health as stacked poker chips. Damage and healing animate the stack.

const MAX_CHIPS := 20
const PER_STACK := 10
var chips: int = MAX_CHIPS
var displayed_chips: float = MAX_CHIPS
var pulse := 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(112, 174)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_chips(value: int) -> void:
	var next_value := clampi(value, 0, MAX_CHIPS)
	if next_value == chips:
		return
	var old_value := chips
	chips = next_value
	var tween := create_tween()
	tween.tween_property(self, "displayed_chips", float(chips), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	scale = Vector2.ONE * 1.08
	tween.parallel().tween_property(self, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pulse = 1.0 if chips > old_value else -1.0
	queue_redraw()


func _process(delta: float) -> void:
	if absf(pulse) > 0.01:
		pulse = move_toward(pulse, 0.0, delta * 3.5)
		queue_redraw()


func _draw() -> void:
	draw_string(ThemeDB.fallback_font, Vector2(4, 14), "HEALTH", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#f0d49b"))
	for i in MAX_CHIPS:
		var column := floori(float(i) / PER_STACK)
		draw_chip(Vector2(24 + column * 42, 138 - (i % PER_STACK) * 7), i < roundi(displayed_chips))
	var health_color := Color("#79d69a") if pulse > 0.0 else Color("#f0d49b")
	draw_string(ThemeDB.fallback_font, Vector2(4, 164), "%02d / %02d" % [chips, MAX_CHIPS], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, health_color)


func ellipse(center: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	for step in 25:
		var angle := TAU * step / 24.0
		points.append(center + Vector2(cos(angle) * 17.0, sin(angle) * 5.5))
	return points


func draw_chip(center: Vector2, full: bool) -> void:
	var edge := Color("#8e1420") if full else Color("#45454a")
	var top := Color("#c92535") if full else Color("#6b6b70")
	var mark := Color.WHITE if full else Color("#9a9a9e")
	draw_colored_polygon(ellipse(center + Vector2(0, 5)), edge)
	draw_rect(Rect2(center.x - 17, center.y, 34, 5), edge)
	for x in [-12, -2, 8]:
		draw_rect(Rect2(center.x + x, center.y + 4, 3, 4), mark)
	draw_colored_polygon(ellipse(center), top)
	draw_polyline(ellipse(center), mark, 1.0, true)
