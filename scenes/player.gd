
extends CharacterBody3D

@onready var first_person_camera: Camera3D = $FirstPersonCamera
@onready var speed_label: Label = $CanvasLayer/SpeedLabel
@onready var footstep_audio: AudioStreamPlayer = $FootstepAudio
@onready var reward_audio: AudioStreamPlayer = $RewardAudio

const FOOTSTEP_SOUNDS: Array[AudioStream] = [
	preload("res://Audio/footstep_1.wav"),
	preload("res://Audio/footstep_2.wav")
]

# --------------------------------------------------
# RESPAWN
# --------------------------------------------------

@export var FALL_LIMIT: float = -35.0

var spawn_position: Vector3
var footstep_timer: float = 0.0
var chip_bar: Control
var home_position: Vector3
var was_grounded: bool = true


# --------------------------------------------------
# MOVEMENT SETTINGS
# --------------------------------------------------

const WALK_SPEED: float = 9.0
const SPRINT_SPEED: float = 15.0
const JUMP_VELOCITY: float = 7.5

const GROUND_ACCELERATION: float = 42.0
const GROUND_BRAKING: float = 48.0
const AIR_ACCELERATION: float = 9.0
const AIR_DRAG: float = 0.8
const MAX_AIR_SPEED: float = 18.0


# --------------------------------------------------
# SLIDE SETTINGS
# --------------------------------------------------

const SLIDE_SPEED: float = 16.0
const SLIDE_DURATION: float = 0.7
const SLIDE_COOLDOWN: float = 1.0
const SLIDE_CAMERA_DROP: float = 0.45

var is_sliding: bool = false
var slide_timer: float = 0.0
var slide_cooldown_timer: float = 0.0
var slide_direction: Vector3 = Vector3.ZERO
var slide_requested: bool = false
var dash_requested: bool = false
var dash_cooldown: float = 0.0
var dash_flash_timer: float = 0.0


# --------------------------------------------------
# WALL SETTINGS
# --------------------------------------------------

const WALL_JUMP_UP: float = 11.0
const WALL_JUMP_PUSH: float = 14.0
const WALL_JUMP_GRACE: float = 0.25

const WALL_RUN_SPEED: float = 12.0
const WALL_RUN_DURATION: float = 1.8
const WALL_RUN_FALL_SPEED: float = 0.8
const WALL_RUN_JUMP_BOOST: float = 11.0
const WALL_RUN_JUMP_PUSH: float = 16.0

const WALL_SLIDE_SPEED: float = 3.5
const WALL_NORMAL_Y_LIMIT: float = 0.2

var is_wall_running: bool = false
var is_wall_sliding: bool = false

var wall_run_timer: float = 0.0
var wall_run_cooldown: float = 0.0
var wall_jump_grace_timer: float = 0.0

var last_wall_normal: Vector3 = Vector3.ZERO
var was_on_wall: bool = false


# --------------------------------------------------
# CAMERA
# --------------------------------------------------

var camera_stand_position: Vector3

const CAMERA_RECOVERY_SPEED: float = 12.0
const WALL_RUN_CAMERA_TILT: float = 0.12
const CAMERA_TILT_SPEED: float = 8.0


# --------------------------------------------------
# INPUT
# --------------------------------------------------

var jump_requested: bool = false


# --------------------------------------------------
# READY
# --------------------------------------------------

func _ready() -> void:
	spawn_position = global_position
	home_position = global_position
	var third := preload("res://character/third_person.gd").new()
	add_child.call_deferred(third)
	chip_bar = preload("res://chip_bar.gd").new()
	chip_bar.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	chip_bar.position = Vector2(14, -184)
	chip_bar.custom_minimum_size = Vector2(112, 174)
	chip_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# The player's CanvasLayer is added by Main.tscn.
	$CanvasLayer.add_child.call_deferred(chip_bar)
	add_to_group("player")
	footstep_audio.bus = "SFX" if AudioServer.get_bus_index("SFX") >= 0 else "Master"
	reward_audio.bus = "SFX" if AudioServer.get_bus_index("SFX") >= 0 else "Master"
	camera_stand_position = first_person_camera.position

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# --------------------------------------------------
# INPUT
# --------------------------------------------------

func _input(event: InputEvent) -> void:

	if event is InputEventKey and event.pressed and not event.echo:

		if event.keycode == KEY_SPACE:
			jump_requested = true

		elif event.keycode == KEY_CTRL:
			slide_requested = true
		elif event.keycode == KEY_Q:
			dash_requested = true


# --------------------------------------------------
# GET MOVEMENT DIRECTION
# --------------------------------------------------

func get_movement_direction() -> Vector3:

	var input_dir := Vector2.ZERO

	if Input.is_key_pressed(KEY_W):
		input_dir.y -= 1

	if Input.is_key_pressed(KEY_S):
		input_dir.y += 1

	if Input.is_key_pressed(KEY_A):
		input_dir.x -= 1

	if Input.is_key_pressed(KEY_D):
		input_dir.x += 1

	input_dir = input_dir.normalized()

	var direction := Vector3.ZERO

	if input_dir != Vector2.ZERO:

		var camera_basis := first_person_camera.global_transform.basis

		direction = (
			camera_basis.x * input_dir.x
			+ camera_basis.z * input_dir.y
		)

		direction.y = 0
		direction = direction.normalized()

	return direction


# --------------------------------------------------
# GET WALL NORMAL
# --------------------------------------------------

func get_vertical_wall_normal() -> Vector3:

	for i in range(get_slide_collision_count()):

		var collision := get_slide_collision(i)
		var normal := collision.get_normal()

		if absf(normal.y) <= WALL_NORMAL_Y_LIMIT:
			return normal.normalized()

	return Vector3.ZERO


# --------------------------------------------------
# PHYSICS
# --------------------------------------------------

func _physics_process(delta: float) -> void:

	# Timers
	slide_timer = maxf(slide_timer - delta, 0.0)
	dash_cooldown = maxf(dash_cooldown - delta, 0.0)
	dash_flash_timer = maxf(dash_flash_timer - delta, 0.0)
	slide_cooldown_timer = maxf(slide_cooldown_timer - delta, 0.0)
	wall_run_cooldown = maxf(wall_run_cooldown - delta, 0.0)
	wall_jump_grace_timer = maxf(wall_jump_grace_timer - delta, 0.0)

	if slide_timer <= 0.0:
		is_sliding = false

	# Movement direction
	var direction := get_movement_direction()

	var forward := -first_person_camera.global_transform.basis.z
	forward.y = 0
	forward = forward.normalized()

	# Sprint
	var current_speed := WALK_SPEED

	if Input.is_key_pressed(KEY_SHIFT):
		current_speed = SPRINT_SPEED

	var run_manager := get_tree().get_first_node_in_group("run_manager")
	if run_manager != null:
		current_speed *= float(run_manager.get("movement_multiplier"))

	# Gravity
	if not is_on_floor():
		velocity += get_gravity() * delta

	# --------------------------------------------------
	# DASH
	# --------------------------------------------------
	if dash_requested:
		if dash_cooldown <= 0.0:
			var dash_direction := -first_person_camera.global_transform.basis.z
			dash_direction.y = 0.0
			dash_direction = dash_direction.normalized()
			velocity.x += dash_direction.x * 14.0
			velocity.z += dash_direction.z * 14.0
			dash_cooldown = 1.25
			dash_flash_timer = 0.18
			play_player_sfx("dash", randf_range(0.96, 1.04), -2.0)
			flash_screen(Color(0.15, 0.75, 1.0, 0.13))
		dash_requested = false

	# --------------------------------------------------
	# NORMAL JUMP
	# --------------------------------------------------

	if jump_requested:

		if is_on_floor():

			velocity.y = JUMP_VELOCITY
			play_player_sfx("dash", 1.22, -9.0)

		elif is_wall_running or wall_jump_grace_timer > 0.0:

			var normal := last_wall_normal
			normal.y = 0

			if normal.length() > 0.01:

				normal = normal.normalized()

				velocity.x = normal.x * WALL_RUN_JUMP_PUSH
				velocity.z = normal.z * WALL_RUN_JUMP_PUSH
				velocity.y = WALL_RUN_JUMP_BOOST

				is_wall_running = false
				wall_run_timer = 0.0
				wall_run_cooldown = 0.25
				wall_jump_grace_timer = 0.0

		elif is_on_wall():

			var normal := get_wall_normal()
			normal.y = 0

			if normal.length() > 0.01:

				normal = normal.normalized()

				velocity.x = normal.x * WALL_JUMP_PUSH
				velocity.z = normal.z * WALL_JUMP_PUSH
				velocity.y = WALL_JUMP_UP

		jump_requested = false

	# --------------------------------------------------
	# SLIDE START
	# --------------------------------------------------

	if slide_requested:

		if (
			is_on_floor()
			and not is_sliding
			and slide_cooldown_timer <= 0.0
		):

			var horizontal_speed := Vector2(velocity.x, velocity.z).length()

			if horizontal_speed > 0.5:

				is_sliding = true
				play_player_sfx("slide", randf_range(0.94, 1.06), -4.0)
				slide_timer = SLIDE_DURATION
				slide_cooldown_timer = SLIDE_COOLDOWN

				if direction.length() > 0.01:
					slide_direction = direction
				else:
					slide_direction = Vector3(velocity.x, 0, velocity.z).normalized()

		slide_requested = false

	# --------------------------------------------------
	# WALL DETECTION
	# --------------------------------------------------

	var wall_normal := get_vertical_wall_normal()

	var touching_wall := (
		wall_normal.length() > 0.01
		and not is_on_floor()
	)

	var can_run := (
		touching_wall
		and absf(wall_normal.dot(forward)) < 0.65
		and Input.is_key_pressed(KEY_W)
		and not is_sliding
		and wall_run_cooldown <= 0.0
		and wall_run_timer < WALL_RUN_DURATION
	)

	# --------------------------------------------------
	# WALL RUN
	# --------------------------------------------------

	if can_run:

		if not is_wall_running:
			last_wall_normal = wall_normal

		is_wall_running = true
		wall_run_timer += delta

		var wall_direction := Vector3.UP.cross(wall_normal).normalized()

		if wall_direction.dot(forward) < 0:
			wall_direction = -wall_direction

		velocity.x = wall_direction.x * WALL_RUN_SPEED
		velocity.z = wall_direction.z * WALL_RUN_SPEED
		velocity.y = -WALL_RUN_FALL_SPEED

	else:

		if is_wall_running:
			wall_run_cooldown = 0.35

		is_wall_running = false

	# Wall grace period
	if was_on_wall and not touching_wall:
		wall_jump_grace_timer = WALL_JUMP_GRACE

	if touching_wall:
		last_wall_normal = wall_normal

	# --------------------------------------------------
	# SLIDE MOVEMENT
	# --------------------------------------------------

	if is_sliding:

		velocity.x = slide_direction.x * SLIDE_SPEED
		velocity.z = slide_direction.z * SLIDE_SPEED

	# --------------------------------------------------
	# NORMAL MOVEMENT
	# --------------------------------------------------

	elif not is_wall_running:

		var horizontal_velocity := Vector3(velocity.x, 0.0, velocity.z)

		if is_on_floor():
			# Responsive ground control: accelerate while moving,
			# brake firmly when the player releases the movement keys.
			if direction.length() > 0.01:
				var target_velocity := direction * current_speed
				horizontal_velocity = horizontal_velocity.move_toward(
					target_velocity,
					GROUND_ACCELERATION * delta
				)
			else:
				horizontal_velocity = horizontal_velocity.move_toward(
					Vector3.ZERO,
					GROUND_BRAKING * delta
				)
		else:
			# Air control changes your trajectory without deleting
			# the momentum you carried into the jump.
			if direction.length() > 0.01:
				horizontal_velocity += direction * AIR_ACCELERATION * delta

			var air_speed_limit := maxf(current_speed, MAX_AIR_SPEED)
			if horizontal_velocity.length() > air_speed_limit:
				horizontal_velocity = horizontal_velocity.normalized() * air_speed_limit
			else:
				horizontal_velocity = horizontal_velocity.move_toward(
					Vector3.ZERO,
					AIR_DRAG * delta
				)

		velocity.x = horizontal_velocity.x
		velocity.z = horizontal_velocity.z

	# --------------------------------------------------
	# WALL SLIDING
	# --------------------------------------------------

	if touching_wall and velocity.y < 0.0 and not is_wall_running:

		is_wall_sliding = true
		velocity.y = maxf(velocity.y, -WALL_SLIDE_SPEED)

	else:

		is_wall_sliding = false

	# --------------------------------------------------
	# MOVE
	# --------------------------------------------------

	move_and_slide()

	# Refresh wall state after movement
	var after_normal := get_vertical_wall_normal()

	var touching_after := (
		after_normal.length() > 0.01
		and not is_on_floor()
	)

	if touching_after:
		last_wall_normal = after_normal

	if is_on_floor():
		wall_run_timer = 0.0
		wall_jump_grace_timer = 0.0

	was_on_wall = touching_after

	# --------------------------------------------------
	# RESPAWN
	# --------------------------------------------------

	if global_position.y < FALL_LIMIT:
		respawn_player()
		take_damage(5)

	update_footsteps(delta)
	# Camera and HUD
	update_slide_camera(delta)
	update_speedometer()


# --------------------------------------------------
# CAMERA
# --------------------------------------------------

func update_slide_camera(delta: float) -> void:

	var target := camera_stand_position

	if is_sliding:
		target.y -= SLIDE_CAMERA_DROP

	first_person_camera.position = first_person_camera.position.lerp(
		target,
		minf(CAMERA_RECOVERY_SPEED * delta, 1.0)
	)

	# Subtle camera roll communicates wall-running without obscuring aim.
	var target_tilt := 0.0
	if is_wall_running:
		var side := first_person_camera.global_transform.basis.x.dot(last_wall_normal)
		target_tilt = -signf(side) * WALL_RUN_CAMERA_TILT

	first_person_camera.rotation.z = lerpf(
		first_person_camera.rotation.z,
		target_tilt,
		minf(CAMERA_TILT_SPEED * delta, 1.0)
	)


# --------------------------------------------------
# SPEEDOMETER
# --------------------------------------------------


func update_speedometer() -> void:

	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var vertical_speed := absf(velocity.y)

	var status := "Idle"

	if is_sliding:
		status = "Sliding"

	elif is_wall_running:
		status = "Wall Running"
	elif dash_flash_timer > 0.0:
		status = "Dashing"

	elif is_wall_sliding:
		status = "Wall Sliding"

	elif not is_on_floor() and velocity.y > 0.1:
		status = "Jumping"

	elif not is_on_floor() and velocity.y < -0.1:
		status = "Falling"

	elif horizontal_speed > 0.5 and Input.is_key_pressed(KEY_SHIFT):
		status = "Sprinting"

	elif horizontal_speed > 0.5:
		status = "Walking"

	speed_label.text = (
		"Horizontal: " + str(snappedf(horizontal_speed, 0.1))
		+ "\nVertical: " + str(snappedf(velocity.y, 0.1))
		+ "\nStatus: " + status
	)



# --------------------------------------------------
# RESPAWN
# --------------------------------------------------

func respawn_player() -> void:

	global_position = spawn_position
	velocity = Vector3.ZERO

	is_sliding = false
	is_wall_running = false
	is_wall_sliding = false

	slide_timer = 0.0
	slide_cooldown_timer = 0.0

	wall_run_timer = 0.0
	wall_run_cooldown = 0.0
	wall_jump_grace_timer = 0.0

	jump_requested = false
	slide_requested = false
	dash_requested = false
	dash_cooldown = 0.0
	dash_flash_timer = 0.0

	was_on_wall = false

	last_wall_normal = Vector3.ZERO

	first_person_camera.position = camera_stand_position
	first_person_camera.rotation.z = 0.0


# --------------------------------------------------
# AUDIO
# --------------------------------------------------

func update_footsteps(delta: float) -> void:
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	if is_on_floor() and horizontal_speed > 1.5 and not is_sliding:
		footstep_timer -= delta
		if footstep_timer <= 0.0:
			footstep_audio.stream = FOOTSTEP_SOUNDS[randi_range(0, FOOTSTEP_SOUNDS.size() - 1)]
			footstep_audio.pitch_scale = randf_range(0.92, 1.08)
			footstep_audio.play()
			footstep_timer = 0.34 if Input.is_key_pressed(KEY_SHIFT) else 0.48
	else:
		footstep_timer = minf(footstep_timer, 0.12)

func take_damage(amount: int = 1) -> void:
	play_player_sfx("hit", randf_range(0.9, 0.98), -1.0)
	chip_bar.set_chips(chip_bar.chips - amount)
	flash_screen(Color(0.9, 0.05, 0.1, 0.35))
	if chip_bar.chips <= 0:
		# Bust: refill the stack and start the score over.
		var run_manager := get_tree().get_first_node_in_group("run_manager")
		if run_manager != null:
			run_manager.reset_run()
		spawn_position = home_position
		respawn_player()
		chip_bar.set_chips(chip_bar.MAX_CHIPS)


# Quick screen tint so hits and heals are felt.
func flash_screen(color: Color) -> void:
	var flash := ColorRect.new()
	flash.color = color
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$CanvasLayer.add_child(flash)
	var tween := flash.create_tween()
	tween.tween_property(flash, "color:a", 0.0, 0.35)
	tween.tween_callback(flash.queue_free)


func heal(amount: int) -> void:
	if chip_bar.chips < chip_bar.MAX_CHIPS:
		flash_screen(Color(0.2, 0.9, 0.4, 0.2))
	chip_bar.set_chips(chip_bar.chips + amount)


func play_reward_sound() -> void:
	reward_audio.play()


func play_player_sfx(sound_id: String, pitch: float = 1.0, volume_db: float = 0.0) -> void:
	var manager := get_tree().get_first_node_in_group("run_manager")
	if manager != null:
		manager.play_sfx(sound_id, pitch, volume_db)
