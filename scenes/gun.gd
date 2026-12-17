
extends Node3D

# Camera and weapon
@onready var player_camera: Camera3D = get_parent() as Camera3D
@onready var weapon_model: Node3D = $WeaponModel

# HUD
@onready var ammo_label: Label = get_node("../../CanvasLayer/AmmoLabel")
@onready var hit_marker: Label = get_node("../../CanvasLayer/HitMarker")

# Muzzle flash
@onready var flash_light: OmniLight3D = $WeaponModel/MuzzleFlash/FlashLight
@onready var flash_mesh: MeshInstance3D = $WeaponModel/MuzzleFlash/FlashMesh

@export var projectile_scene: PackedScene
@export var shot_sound: AudioStream
@export var reload_sound: AudioStream

@onready var shot_audio: AudioStreamPlayer = get_node_or_null("ShotAudio")
@onready var reload_audio: AudioStreamPlayer = get_node_or_null("ReloadAudio")

@onready var muzzle_flash: Node3D = $WeaponModel/MuzzleFlash
# Weapon settings
var DAMAGE: float = 20.0
var MAGAZINE_SIZE: int = 12
var FIRE_RATE: float = 0.25
var RELOAD_TIME: float = 1.5
const FLASH_DURATION: float = 0.07

# Weapon positions
const HIP_POSITION := Vector3(0.3, -0.25, -0.6)
const AIM_POSITION := Vector3(0.0, -0.16, -0.35)

# Ammunition
var ammo: int = MAGAZINE_SIZE
var reserve_ammo: int = 48

# Two carried weapons: keys 1 / 2 or the mouse wheel.
var weapons: Array[Dictionary] = [
	{"name": "REVOLVER", "damage": 24.0, "mag": 12, "rate": 0.25, "reload": 1.5, "pellets": 1, "spread": 0.0, "ammo": 12, "reserve": 48, "max": 48},
	{"name": "SHOTGUN", "damage": 11.0, "mag": 6, "rate": 0.8, "reload": 2.0, "pellets": 8, "spread": 0.06, "ammo": 6, "reserve": 30, "max": 30}
]
var slot: int = 0
var switch_count: int = 0
var models: Node3D

# Weapon state
var is_aiming: bool = false
var is_reloading: bool = false
var can_fire: bool = true

# Recoil
var recoil_offset: float = 0.0

# Timers
var flash_timer: float = 0.0
var hit_marker_timer: float = 0.0
var fire_cooldown: float = 0.0


func _ready() -> void:
	add_to_group("weapon")
	$WeaponModel/PistolBody.visible = false
	models = preload("res://weapons/gun_models.gd").build()
	weapon_model.add_child(models)
	ammo_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	ammo_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	ammo_label.offset_left = -330
	ammo_label.offset_right = -24
	ammo_label.offset_top = -72
	ammo_label.offset_bottom = -28
	ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ammo_label.add_theme_stylebox_override("normal", preload("res://run_manager.gd").plate(Color(0.03, 0.01, 0.02, 0.78), Color("#8c6a31"), 1, 8, 14, 5))
	ammo_label.add_theme_font_size_override("font_size", 22)
	ammo_label.add_theme_color_override("font_color", Color("#f4d69b"))
	ammo_label.add_theme_color_override("font_shadow_color", Color("#170b10"))
	ammo_label.add_theme_constant_override("shadow_offset_x", 2)
	ammo_label.add_theme_constant_override("shadow_offset_y", 2)
	equip.call_deferred(0, false)
	ensure_sfx_bus()
	shot_sound = preload("res://Audio/fx_revolver.wav")
	reload_sound = preload("res://Audio/reload_mechanical.wav")
	if shot_audio:
		shot_audio.bus = "SFX" if AudioServer.get_bus_index("SFX") >= 0 else "Master"
	if reload_audio:
		reload_audio.bus = "SFX" if AudioServer.get_bus_index("SFX") >= 0 else "Master"
	print("GUN SYSTEM READY")

	weapon_model.position = HIP_POSITION

	flash_light.visible = false
	flash_mesh.visible = false
	hit_marker.visible = false

	update_ammo_display()


func equip(index: int, store: bool = true) -> void:
	if store:
		if index == slot:
			return
		weapons[slot].ammo = ammo
		weapons[slot].reserve = reserve_ammo
	slot = index
	switch_count += 1
	var w := weapons[slot]
	var manager := get_tree().get_first_node_in_group("run_manager")
	var upgrade_data: Dictionary = manager.get("upgrade_levels") if manager != null else {}
	var damage_level := int(upgrade_data.get("damage", 0))
	var reload_level := int(upgrade_data.get("reload", 0))
	var magazine_level := int(upgrade_data.get("magazine", 0))
	DAMAGE = float(w.damage) * (1.0 + damage_level * 0.08)
	MAGAZINE_SIZE = int(w.mag) + magazine_level * 2
	FIRE_RATE = w.rate
	RELOAD_TIME = maxf(0.45, float(w.reload) * (1.0 - reload_level * 0.08))
	ammo = mini(int(w.ammo), MAGAZINE_SIZE)
	reserve_ammo = int(w.reserve)
	is_reloading = false
	can_fire = false
	fire_cooldown = 0.3
	for i in 2:
		models.get_child(i).visible = i == slot
	weapon_model.position = HIP_POSITION + Vector3(0, -0.16, 0.12)
	weapon_model.rotation = Vector3(-0.12, 0.0, 0.0)
	var switch_tween := create_tween()
	switch_tween.set_parallel(true)
	switch_tween.tween_property(weapon_model, "position", HIP_POSITION, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	switch_tween.tween_property(weapon_model, "rotation", Vector3.ZERO, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	update_ammo_display()


func apply_permanent_upgrades() -> void:
	if weapons.is_empty():
		return
	weapons[slot].ammo = ammo
	weapons[slot].reserve = reserve_ammo
	equip(slot, false)


func refill() -> void:
	var manager := get_tree().get_first_node_in_group("run_manager")
	var upgrade_data: Dictionary = manager.get("upgrade_levels") if manager != null else {}
	var reserve_bonus := int(upgrade_data.get("reserve", 0)) * 12
	for w in weapons:
		w.reserve = int(w.max) + reserve_bonus
	reserve_ammo = weapons[slot].reserve
	update_ammo_display()


func show_hit(critical: bool) -> void:
	var feedback := get_tree().get_first_node_in_group("run_manager")
	if feedback != null:
		feedback.play_sfx("critical" if critical else "hit", randf_range(0.97, 1.04), -3.0)
	hit_marker.text = "CRITICAL!" if critical else "X"
	hit_marker.position = get_viewport().get_visible_rect().size / 2.0 + Vector2(-hit_marker.size.x / 2.0, 12)
	hit_marker.visible = true
	hit_marker_timer = 0.25


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_1, KEY_2]:
		equip(0 if event.keycode == KEY_1 else 1)
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		equip(1 - slot)

	# Left click: shoot
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			fire()

		# Right click: aim
		if event.button_index == MOUSE_BUTTON_RIGHT:
			is_aiming = event.pressed

	# R: reload
	if event is InputEventKey:
		if event.keycode == KEY_R and event.pressed and not event.echo:
			reload()


func _process(delta: float) -> void:

	# Fire cooldown
	if fire_cooldown > 0.0:
		fire_cooldown -= delta

		if fire_cooldown <= 0.0:
			can_fire = true

	# Weapon aiming position
	var target_position := HIP_POSITION

	if is_aiming:
		target_position = AIM_POSITION

	# Recoil recovery
	recoil_offset = lerpf(
		recoil_offset,
		0.0,
		minf(12.0 * delta, 1.0)
	)

	var final_position = target_position + Vector3(
		0.0,
		0.0,
		recoil_offset
	)

	weapon_model.position = weapon_model.position.lerp(
		final_position,
		minf(12.0 * delta, 1.0)
	)
	weapon_model.rotation.x = lerpf(weapon_model.rotation.x, 0.0, minf(10.0 * delta, 1.0))
	weapon_model.rotation.z = lerpf(weapon_model.rotation.z, 0.0, minf(12.0 * delta, 1.0))

	# Gentle movement bob adds life without affecting aim.
	var moving := Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_D)
	if moving and not is_aiming and not is_reloading:
		weapon_model.position.y += sin(Time.get_ticks_msec() * 0.012) * 0.0008

	# Muzzle flash timer
	if flash_timer > 0.0:
		flash_timer -= delta

		if flash_timer <= 0.0:
			flash_light.visible = false
			flash_mesh.visible = false

	# Hit marker timer
	if hit_marker_timer > 0.0:
		hit_marker_timer -= delta

		if hit_marker_timer <= 0.0:
			hit_marker.visible = false



func fire() -> void:

	if not can_fire or is_reloading:
		return

	if ammo <= 0:
		print("OUT OF AMMO! Press R to reload.")
		var manager := get_tree().get_first_node_in_group("run_manager")
		if manager != null:
			manager.play_sfx("dry_fire", randf_range(0.95, 1.05), -2.0)
		return

	can_fire = false
	fire_cooldown = FIRE_RATE

	ammo -= 1
	update_ammo_display()

	print("PROJECTILE FIRED! Ammo: ", ammo, "/", reserve_ammo)

	# Optional gunshot sound (assign an AudioStream in the Inspector).
	var feedback := get_tree().get_first_node_in_group("run_manager")
	if feedback != null:
		feedback.play_sfx("shotgun" if slot == 1 else "revolver", randf_range(0.96, 1.04), -1.0)
	elif shot_audio != null and shot_sound != null:
		shot_audio.stream = shot_sound
		shot_audio.play()

	# Muzzle flash
	flash_light.visible = true
	flash_mesh.visible = true
	flash_light.light_energy = 4.5 if slot == 0 else 6.0
	flash_mesh.scale = Vector3.ONE * (1.35 if slot == 0 else 1.75)
	var flash_tween := create_tween()
	flash_tween.tween_property(flash_mesh, "scale", Vector3.ONE * 0.7, FLASH_DURATION)
	flash_timer = FLASH_DURATION

	# Recoil
	if is_aiming:
		recoil_offset = minf(recoil_offset + 0.025, 0.15)
	else:
		recoil_offset = minf(recoil_offset + 0.06, 0.2)
	weapon_model.rotation.x = -0.10 if slot == 0 else -0.17
	weapon_model.rotation.z = randf_range(-0.025, 0.025)

	# Create projectile
	if projectile_scene == null:
		push_error("Projectile scene has not been assigned!")
		return

	for pellet in weapons[slot].pellets:
		var projectile = projectile_scene.instantiate()

		get_tree().current_scene.add_child(projectile)

		# Aim from the center of the camera
		# Aim the barrel at whatever is under the crosshair, so headshots land.
		var view := get_viewport().get_camera_3d()
		var forward := -view.global_transform.basis.z
		# In third person, start the ray level with the player, not behind them.
		var from := view.global_position + forward * maxf((player_camera.global_position - view.global_position).dot(forward), 0.0)
		var to := from + forward * 100.0
		var query := PhysicsRayQueryParameters3D.create(from, to)
		query.exclude = [(get_tree().get_first_node_in_group("player") as CollisionObject3D).get_rid()]
		var aimed := get_world_3d().direct_space_state.intersect_ray(query)
		if not aimed.is_empty():
			to = aimed.position
		var direction := (to - muzzle_flash.global_position).normalized()

		# Start projectile at the barrel
		projectile.global_position = muzzle_flash.global_position
		projectile.direction = (direction + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * weapons[slot].spread).normalized()
		projectile.damage = DAMAGE
		var run_manager := get_tree().get_first_node_in_group("run_manager")
		if run_manager != null:
			projectile.damage *= float(run_manager.get("damage_multiplier"))

		# Rotate projectile toward its direction
		projectile.look_at(
			projectile.global_position + projectile.direction,
			Vector3.UP
		)

func reload() -> void:
	if is_reloading:
		return

	if ammo >= MAGAZINE_SIZE:
		print("MAGAZINE ALREADY FULL")
		return

	if reserve_ammo <= 0:
		print("NO RESERVE AMMUNITION")
		return

	is_reloading = true
	can_fire = false
	update_ammo_display()
	var reload_tween := create_tween()
	reload_tween.tween_property(weapon_model, "position", HIP_POSITION + Vector3(0.0, -0.18, 0.12), RELOAD_TIME * 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	reload_tween.parallel().tween_property(weapon_model, "rotation", Vector3(-0.32, 0.08, -0.04), RELOAD_TIME * 0.35)
	reload_tween.tween_property(weapon_model, "position", HIP_POSITION, RELOAD_TIME * 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	reload_tween.parallel().tween_property(weapon_model, "rotation", Vector3.ZERO, RELOAD_TIME * 0.45)

	var reload_feedback := get_tree().get_first_node_in_group("run_manager")
	if reload_feedback != null:
		reload_feedback.play_sfx("reload_click", randf_range(0.96, 1.04), -2.0)
	if reload_audio != null and reload_sound != null:
		reload_audio.bus = "SFX" if AudioServer.get_bus_index("SFX") >= 0 else "Master"
		reload_audio.stream = reload_sound
		reload_audio.play()

	print("RELOADING...")

	var run_manager := get_tree().get_first_node_in_group("run_manager")
	if run_manager != null:
		reload_tween.set_speed_scale(maxf(float(run_manager.get("reload_multiplier")), 0.1))
	var started_at := switch_count
	await get_tree().create_timer(RELOAD_TIME / maxf(float(run_manager.get("reload_multiplier")) if run_manager != null else 1.0, 0.1)).timeout
	if started_at != switch_count:
		return

	var needed_ammo = MAGAZINE_SIZE - ammo
	var loaded_ammo = mini(needed_ammo, reserve_ammo)

	ammo += loaded_ammo
	reserve_ammo -= loaded_ammo

	is_reloading = false
	can_fire = true

	update_ammo_display()
	if reload_feedback != null:
		reload_feedback.play_sfx("reload_finish", randf_range(0.97, 1.04), -1.0)

	print("RELOAD COMPLETE: ", ammo, "/", reserve_ammo)


func show_hit_marker() -> void:

	hit_marker.visible = true
	hit_marker_timer = 0.15


func update_ammo_display() -> void:

	var rarity := "✦" if slot == 0 else "◆"
	ammo_label.text = "%s  %s   %02d  /  %02d" % [rarity, weapons[slot].name, ammo, reserve_ammo]
	if is_reloading:
		ammo_label.text = "↻  RELOADING  •  " + ammo_label.text


func ensure_sfx_bus() -> void:
	if AudioServer.get_bus_index("SFX") == -1:
		var bus_index := AudioServer.bus_count
		AudioServer.add_bus(bus_index)
		AudioServer.set_bus_name(bus_index, "SFX")
		AudioServer.set_bus_send(bus_index, "Master")
