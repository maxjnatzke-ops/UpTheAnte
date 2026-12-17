extends RefCounted

# Central source of truth for card rules, rarity, art and synergies.

const CARDS := {
	"strength": {"name":"STRENGTH", "rarity":"COMMON", "kind":"PASSIVE", "desc":"Deal 15% more weapon damage per level.", "stat":"damage", "value":0.15, "art":0},
	"the_chariot": {"name":"THE CHARIOT", "rarity":"COMMON", "kind":"PASSIVE", "desc":"Move 8% faster per level.", "stat":"speed", "value":0.08, "art":1},
	"wheel_of_fortune": {"name":"WHEEL OF FORTUNE", "rarity":"COMMON", "kind":"PASSIVE", "desc":"Earn 10% more score per level.", "stat":"score", "value":0.10, "art":2},
	"the_magician": {"name":"THE MAGICIAN", "rarity":"RARE", "kind":"PASSIVE", "desc":"Reload 9% faster per level.", "stat":"reload", "value":0.09, "art":3},
	"the_empress": {"name":"THE EMPRESS", "rarity":"RARE", "kind":"PASSIVE", "desc":"Gain 1 House Chip per level every 12 eliminations.", "stat":"chips", "value":1.0, "art":4},
	"the_devil": {"name":"THE DEVIL", "rarity":"RARE", "kind":"PASSIVE", "desc":"Restore 1 health per level every 6 eliminations.", "stat":"healing", "value":1.0, "art":5},
	"death": {"name":"DEATH", "rarity":"EPIC", "kind":"PASSIVE", "desc":"Deal 25% more weapon damage per level.", "stat":"damage", "value":0.25, "art":6},
	"the_sun": {"name":"THE SUN", "rarity":"EPIC", "kind":"PASSIVE", "desc":"Gain 20% more score and +3 floor-clear House Chips per level.", "stat":"score", "value":0.20, "art":7},
	"the_world": {"name":"THE WORLD", "rarity":"LEGENDARY", "kind":"PASSIVE", "desc":"Deal 20% more damage and move 10% faster per level.", "stat":"the_world", "value":1.0, "art":8},
	"temperance": {"name":"TEMPERANCE", "rarity":"RARE", "kind":"CONSUMABLE", "desc":"Restore 20 health chips. One use.", "stat":"heal", "value":20.0, "art":9},
	"the_tower": {"name":"THE TOWER", "rarity":"EPIC", "kind":"CONSUMABLE", "desc":"Double weapon damage for 12 seconds. One use.", "stat":"overdrive", "value":12.0, "art":10},
	"justice": {"name":"JUSTICE", "rarity":"COMMON", "kind":"CONSUMABLE", "desc":"Collect 12 House Chips immediately. One use.", "stat":"chips_now", "value":12.0, "art":11}
}

# Which folder under Cards/ holds a card's art (see Cards/README_ART.md).
const TAROT_IDS := ["strength", "the_chariot", "wheel_of_fortune"]


static func family_of(card_id: String) -> String:
	return String(CARDS.get(card_id, {}).get("family", "tarot"))


static func texture_for(card_id: String) -> Texture2D:
	var data: Dictionary = CARDS.get(card_id, CARDS.strength)
	return preload("res://card_art.gd").texture_for(card_id, family_of(card_id), rarity_color(String(data.rarity)))


static func rarity_color(rarity: String) -> Color:
	match rarity:
		"RARE": return Color("#65b9ee")
		"EPIC": return Color("#b58aff")
		"LEGENDARY": return Color("#ffd35a")
		_: return Color("#b7a58a")
