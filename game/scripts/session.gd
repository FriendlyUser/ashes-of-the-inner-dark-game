class_name Session
extends RefCounted
## Carries a few things between the title, the game and the ending.

const SAVE := "user://ashes_save.json"
const EXPLORATION := "user://ashes_exploration.json"

static var stats := {}

static func has_save() -> bool:
	return FileAccess.file_exists(SAVE)

static func wipe() -> void:
	for p in [SAVE, EXPLORATION]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)

static func record_end(game: Node, kit: Node) -> void:
	stats = {}
	if kit:
		stats["time"] = float(kit.get("play_time")) if kit.get("play_time") != null else 0.0
		stats["deaths"] = int(kit.get("deaths")) if kit.get("deaths") != null else 0
		stats["shards"] = int(kit.get("currency")) if kit.get("currency") != null else 0

static func time_text(seconds: float) -> String:
	var s := int(seconds)
	return "%d:%02d:%02d" % [s / 3600, (s / 60) % 60, s % 60]

## A test argument: ?key=value in the web page's address, or -- --key=value on the command line.
static func arg(key: String) -> String:
	var q := ""
	if OS.has_feature("web") and Engine.has_singleton("JavaScriptBridge"):
		var v: Variant = JavaScriptBridge.eval("window.location.search", true)
		q = str(v) if v != null else ""
	for a in OS.get_cmdline_user_args():
		q += "&" + a.trim_prefix("--")
	for part in q.trim_prefix("?").split("&", false):
		var kv := part.split("=")
		if kv.size() == 2 and kv[0] == key:
			return kv[1].uri_decode()
	return ""
