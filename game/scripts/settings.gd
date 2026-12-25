class_name Settings
extends RefCounted
## Player settings kept between sessions (user://ashes_settings.cfg).

const FILE := "user://ashes_settings.cfg"

static func get_value(key: String, default: Variant) -> Variant:
	var c := ConfigFile.new()
	if c.load(FILE) != OK:
		return default
	return c.get_value("settings", key, default)

static func set_value(key: String, value: Variant) -> void:
	var c := ConfigFile.new()
	c.load(FILE)
	c.set_value("settings", key, value)
	c.save(FILE)

## Lite effects: on by default on phones and tablets.
static func lite() -> bool:
	return bool(get_value("lite", OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")))
