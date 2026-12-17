extends RefCounted
# Roster of the 22 Major Arcana (1909 Rider-Waite-Smith scans, public domain).
# Part 1: identity and artwork only. Gameplay abilities are added in a later part.
# Strength, The Chariot and Wheel of Fortune keep their v13 card ids so existing
# pickups, saves and synergies continue to work.

const ART_DIR := "res://Textures/Tarot/Major/"

# number, card id, display name, art file, higher-resolution v13 scan override ("" = none)
const ROSTER := [
	{"number": 0, "id": "major_the_fool", "name": "THE FOOL", "file": "00_the_fool.webp", "art_override": ""},
	{"number": 1, "id": "major_the_magician", "name": "THE MAGICIAN", "file": "01_the_magician.webp", "art_override": ""},
	{"number": 2, "id": "major_the_high_priestess", "name": "THE HIGH PRIESTESS", "file": "02_the_high_priestess.webp", "art_override": ""},
	{"number": 3, "id": "major_the_empress", "name": "THE EMPRESS", "file": "03_the_empress.webp", "art_override": ""},
	{"number": 4, "id": "major_the_emperor", "name": "THE EMPEROR", "file": "04_the_emperor.webp", "art_override": ""},
	{"number": 5, "id": "major_the_hierophant", "name": "THE HIEROPHANT", "file": "05_the_hierophant.webp", "art_override": ""},
	{"number": 6, "id": "major_the_lovers", "name": "THE LOVERS", "file": "06_the_lovers.webp", "art_override": ""},
	{"number": 7, "id": "velvet_shoes", "name": "THE CHARIOT", "file": "07_the_chariot.webp", "art_override": "res://Textures/Tarot/07_Chariot.jpg"},
	{"number": 8, "id": "loaded_dice", "name": "STRENGTH", "file": "08_strength.webp", "art_override": "res://Textures/Tarot/08_Strength.jpg"},
	{"number": 9, "id": "major_the_hermit", "name": "THE HERMIT", "file": "09_the_hermit.webp", "art_override": ""},
	{"number": 10, "id": "house_edge", "name": "WHEEL OF FORTUNE", "file": "10_wheel_of_fortune.webp", "art_override": "res://Textures/Tarot/10_Wheel_of_Fortune.jpg"},
	{"number": 11, "id": "major_justice", "name": "JUSTICE", "file": "11_justice.webp", "art_override": ""},
	{"number": 12, "id": "major_the_hanged_man", "name": "THE HANGED MAN", "file": "12_the_hanged_man.webp", "art_override": ""},
	{"number": 13, "id": "major_death", "name": "DEATH", "file": "13_death.webp", "art_override": ""},
	{"number": 14, "id": "major_temperance", "name": "TEMPERANCE", "file": "14_temperance.webp", "art_override": ""},
	{"number": 15, "id": "major_the_devil", "name": "THE DEVIL", "file": "15_the_devil.webp", "art_override": ""},
	{"number": 16, "id": "major_the_tower", "name": "THE TOWER", "file": "16_the_tower.webp", "art_override": ""},
	{"number": 17, "id": "major_the_star", "name": "THE STAR", "file": "17_the_star.webp", "art_override": ""},
	{"number": 18, "id": "major_the_moon", "name": "THE MOON", "file": "18_the_moon.webp", "art_override": ""},
	{"number": 19, "id": "major_the_sun", "name": "THE SUN", "file": "19_the_sun.webp", "art_override": ""},
	{"number": 20, "id": "major_judgement", "name": "JUDGEMENT", "file": "20_judgement.webp", "art_override": ""},
	{"number": 21, "id": "major_the_world", "name": "THE WORLD", "file": "21_the_world.webp", "art_override": ""},
]

static func all_ids() -> Array[String]:
	var ids: Array[String] = []
	for entry in ROSTER:
		ids.append(String(entry.id))
	return ids


static func entry_for(card_id: String) -> Dictionary:
	for entry in ROSTER:
		if String(entry.id) == card_id:
			return entry
	return {}


static func is_major(card_id: String) -> bool:
	return not entry_for(card_id).is_empty()


static func art_path(card_id: String) -> String:
	var entry := entry_for(card_id)
	if entry.is_empty():
		return ""
	if String(entry.art_override) != "":
		return String(entry.art_override)
	return ART_DIR + String(entry.file)


static func texture_for(card_id: String) -> Texture2D:
	var path := art_path(card_id)
	if path == "" or not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


static func roman(number: int) -> String:
	if number == 0:
		return "0"
	var values := [10, 9, 5, 4, 1]
	var symbols := ["X", "IX", "V", "IV", "I"]
	var out := ""
	var remaining := number
	# 20 and 21 need two tens, so loop.
	for i in values.size():
		while remaining >= int(values[i]):
			out += String(symbols[i])
			remaining -= int(values[i])
	return out
