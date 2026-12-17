extends Camera3D

@export var CAMERA_SENS: float = 0.003

func _ready() -> void:
	# The menu manager controls when the mouse is captured.
	# Do not capture it here: the main menu must remain usable.
	pass

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sensitivity: float = float(Engine.get_meta("mouse_sensitivity", CAMERA_SENS))
		rotation.y -= event.relative.x * sensitivity
		rotation.x -= event.relative.y * sensitivity
		rotation.x = clampf(rotation.x, deg_to_rad(-60.0), deg_to_rad(80.0))
