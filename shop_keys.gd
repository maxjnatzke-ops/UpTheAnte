extends Node
# Lives on the shop's always-processing layer so B / Escape work while paused.

var manager: Node


func _input(event: InputEvent) -> void:
	if manager.shop_open and (event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_B)):
		manager.close_shop()
		get_viewport().set_input_as_handled()
