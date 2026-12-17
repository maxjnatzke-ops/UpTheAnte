extends RefCounted
# One place that finds card pictures. Artists replace files; code never changes.

const EXTENSIONS := ["png", "webp", "jpg", "jpeg"]
const ROOTS := ["user://cards/", "res://Cards/"]
const FALLBACK_SIZE := Vector2i(360, 600)

static var cache: Dictionary = {}


static func texture_for(card_id: String, family: String, tint: Color) -> Texture2D:
	var key := family + "/" + card_id
	if cache.has(key):
		return cache[key]
	var texture := find_file(card_id, family)
	if texture == null:
		texture = placeholder(tint)
	cache[key] = texture
	return texture


# "custom" = loaded from user:// , "project" = from res://Cards, "placeholder" = nothing found.
static func source_of(card_id: String, family: String) -> String:
	for root in ROOTS:
		for ext in EXTENSIONS:
			var path: String = "%s%s/%s.%s" % [root, family, card_id, ext]
			if (root.begins_with("user") and FileAccess.file_exists(path)) or (root.begins_with("res") and ResourceLoader.exists(path)):
				return "custom" if root.begins_with("user") else "project"
	return "placeholder"


static func find_file(card_id: String, family: String) -> Texture2D:
	for root in ROOTS:
		for ext in EXTENSIONS:
			var path: String = "%s%s/%s.%s" % [root, family, card_id, ext]
			if root.begins_with("user"):
				if FileAccess.file_exists(path):
					var image := Image.load_from_file(path)
					if image != null and not image.is_empty():
						image.generate_mipmaps()
						return ImageTexture.create_from_image(image)
			elif ResourceLoader.exists(path):
				var loaded := load(path)
				if loaded is Texture2D:
					return loaded
	return null


static func placeholder(tint: Color) -> Texture2D:
	var image := Image.create(FALLBACK_SIZE.x, FALLBACK_SIZE.y, false, Image.FORMAT_RGBA8)
	image.fill(tint.darkened(0.55))
	for step in 12:
		var inset := 10 + step * 2
		var shade := tint.lerp(Color.WHITE, 0.0 if step % 2 == 0 else 0.25)
		image.fill_rect(Rect2i(inset, inset, FALLBACK_SIZE.x - inset * 2, 3), shade)
		image.fill_rect(Rect2i(inset, FALLBACK_SIZE.y - inset - 3, FALLBACK_SIZE.x - inset * 2, 3), shade)
		image.fill_rect(Rect2i(inset, inset, 3, FALLBACK_SIZE.y - inset * 2), shade)
		image.fill_rect(Rect2i(FALLBACK_SIZE.x - inset - 3, inset, 3, FALLBACK_SIZE.y - inset * 2), shade)
	return ImageTexture.create_from_image(image)


static func clear_cache() -> void:
	cache.clear()
