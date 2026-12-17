extends Node

const SOUNDS := {
	"revolver": preload("res://Audio/fx_revolver.wav"),
	"shotgun": preload("res://Audio/fx_shotgun.wav"),
	"dry_fire": preload("res://Audio/fx_dry_fire.wav"),
	"reload_click": preload("res://Audio/fx_reload_click.wav"),
	"reload_finish": preload("res://Audio/fx_reload_finish.wav"),
	"hit": preload("res://Audio/fx_hit.wav"),
	"critical": preload("res://Audio/fx_critical.wav"),
	"jackpot": preload("res://Audio/fx_jackpot.wav"),
	"dash": preload("res://Audio/fx_dash.wav"),
	"slide": preload("res://Audio/fx_slide.wav"),
	"card": preload("res://Audio/fx_card.wav")
}

func play(sound_id: String, pitch: float = 1.0, volume_db: float = 0.0) -> void:
	if not SOUNDS.has(sound_id):
		return
	var player := AudioStreamPlayer.new()
	player.stream = SOUNDS[sound_id]
	player.bus = "SFX" if AudioServer.get_bus_index("SFX") >= 0 else "Master"
	player.pitch_scale = clampf(pitch, 0.75, 1.35)
	player.volume_db = volume_db
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
