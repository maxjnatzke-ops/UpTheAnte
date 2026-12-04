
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

@onready var muzzle_flash: Node3D = $WeaponModel/MuzzleFlash
# Weapon settings
const DAMAGE: float = 20.0
const MAGAZINE_SIZE: int = 12
const FIRE_RATE: float = 0.25
const RELOAD_TIME: float = 1.5
const FLASH_DURATION: float = 0.07

# Weapon positions
const HIP_POSITION := Vector3(0.3, -0.25, -0.6)
const AIM_POSITION := Vector3(0.0, -0.16, -0.35)

# Ammunition
var ammo: int = MAGAZINE_SIZE
var reserve_ammo: int = 48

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
	print("GUN SYSTEM READY")

	weapon_model.position = HIP_POSITION

	flash_light.visible = false
	flash_mesh.visible = false
	hit_marker.visible = false

	update_ammo_display()


func _input(event: InputEvent) -> void:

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
		return

	can_fire = false
	fire_cooldown = FIRE_RATE

	ammo -= 1
	update_ammo_display()

	print("PROJECTILE FIRED! Ammo: ", ammo, "/", reserve_ammo)

	# Muzzle flash
	flash_light.visible = true
	flash_mesh.visible = true
	flash_timer = FLASH_DURATION

	# Recoil
	if is_aiming:
		recoil_offset = minf(recoil_offset + 0.025, 0.15)
	else:
		recoil_offset = minf(recoil_offset + 0.06, 0.2)

	# Create projectile
	if projectile_scene == null:
		push_error("Projectile scene has not been assigned!")
		return

	var projectile = projectile_scene.instantiate()

	get_tree().current_scene.add_child(projectile)

	# Aim from the center of the camera
	var direction = -player_camera.global_transform.basis.z

	# Start projectile at the barrel
	projectile.global_position = muzzle_flash.global_position
	projectile.direction = direction.normalized()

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

	print("RELOADING...")

	await get_tree().create_timer(RELOAD_TIME).timeout

	var needed_ammo = MAGAZINE_SIZE - ammo
	var loaded_ammo = mini(needed_ammo, reserve_ammo)

	ammo += loaded_ammo
	reserve_ammo -= loaded_ammo

	is_reloading = false
	can_fire = true

	update_ammo_display()

	print("RELOAD COMPLETE: ", ammo, "/", reserve_ammo)


func show_hit_marker() -> void:

	hit_marker.visible = true
	hit_marker_timer = 0.15


func update_ammo_display() -> void:

	ammo_label.text = str(ammo) + " / " + str(reserve_ammo)
