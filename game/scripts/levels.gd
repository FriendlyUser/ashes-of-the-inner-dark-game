class_name Levels
extends RefCounted
## The seven levels of Ashes of the Inner Dark: shared by the world builder (tools/build_world.gd)
## and the game (skins, music, story). Index 0..6; DAWN is the epilogue room.

const PARALLAX := "res://asset_packs/painted_parallax/backgrounds/"
const DATA_DIR := "res://game/data/"

const LIST := [
	{
		"key": "Cinder", "area": "The Cinder Lanes", "subtitle": "Where the lamps went dark",
		"color": "#c8643a", "weather": "ashfall, embers(density=0.3)", "parallax": PARALLAX + "02_chained_cloister.tscn",
		"background": "ember_glow", "boss_background": "blood_moon", "darkness": 0.25,
		"demon": "Dread", "title": "Dread, the Cinder Hound", "sin": "Fear", "recipe": "", "skin": "dread",
		"ability": "dash", "ability_name": "Ember Step", "tint": Color(1.0, 0.72, 0.6), "accent": Color(1.0, 0.45, 0.2),
		"rock": "res://asset_packs/sunken_gardens/freeform/styles/sunken_ruin.freeform.tres", "rock_tint": Color(0.95, 0.78, 0.72),
		"pack": "gardens", "music": "lanes", "boss_hp": 22,
	},
	{
		"key": "Murk", "area": "Murkhollow", "subtitle": "The marsh of a thousand whispers",
		"color": "#5f8a3c", "weather": "spore_cavern", "parallax": PARALLAX + "04_fungal_grotto.tscn",
		"background": "toxic_swamp", "boss_background": "infection", "darkness": 0.3,
		"demon": "Murmur", "title": "Murmur, the Thousand Whispers", "sin": "Doubt", "recipe": "swooper", "skin": "murmur",
		"ability": "double_jump", "ability_name": "Second Breath", "tint": Color(0.7, 1.0, 0.65), "accent": Color(0.6, 1.0, 0.4),
		"rock": "res://asset_packs/mossgrove/freeform/styles/mossy_rock.freeform.tres", "rock_tint": Color(1, 1, 1),
		"pack": "mossgrove", "music": "murk", "boss_hp": 26,
	},
	{
		"key": "Thorn", "area": "Thornwake Cathedral", "subtitle": "Every stone remembers your anger",
		"color": "#a0303c", "weather": "storm", "parallax": PARALLAX + "09_twilight_thorn_thicket.tscn",
		"background": "storm_clouds", "boss_background": "blood_moon, crows", "darkness": 0.2,
		"demon": "Wrath", "title": "Wrath, the Thorn Knight", "sin": "Anger", "recipe": "duelist", "skin": "wrath",
		"ability": "wall_jump", "ability_name": "Thornclimb", "tint": Color(1.0, 0.6, 0.62), "accent": Color(1.0, 0.25, 0.3),
		"rock": "res://asset_packs/mossgrove/freeform/styles/pale_shell.freeform.tres", "rock_tint": Color(0.88, 0.72, 0.74),
		"pack": "mossgrove", "music": "thorn", "boss_hp": 30,
	},
	{
		"key": "Drown", "area": "The Drowned Halls", "subtitle": "Where grief is kept under water",
		"color": "#3a6ea8", "weather": "wormways, drizzle", "parallax": PARALLAX + "08_flooded_aqueduct_halls.tscn",
		"background": "deep_water", "boss_background": "deep_water, jellyfish", "darkness": 0.35,
		"demon": "Lament", "title": "Lament, the Drowned Mother", "sin": "Grief", "recipe": "hanging_matriarch", "skin": "lament",
		"ability": "glide", "ability_name": "Mourning Veil", "tint": Color(0.62, 0.8, 1.0), "accent": Color(0.5, 0.8, 1.0),
		"rock": "res://asset_packs/mossgrove/freeform/styles/mossy_rock.freeform.tres", "rock_tint": Color(0.62, 0.78, 1.0),
		"pack": "mossgrove", "music": "drown", "boss_hp": 34,
	},
	{
		"key": "Mirror", "area": "Mirrorglass Shrine", "subtitle": "Every reflection is a stranger",
		"color": "#9a6ad8", "weather": "glitter, light_shafts(color=Color(0.85, 0.75, 1.0, 0.35))", "parallax": PARALLAX + "06_abandoned_crystal_shrine.tscn",
		"background": "crystal_cave", "boss_background": "arcane_vortex", "darkness": 0.15,
		"demon": "Vesper", "title": "Vesper, the Mirror Wraith", "sin": "Shame", "recipe": "twin_swooper", "skin": "vesper",
		"ability": "super_attack", "ability_name": "Shatterlight", "tint": Color(0.85, 0.72, 1.0), "accent": Color(0.8, 0.5, 1.0),
		"rock": "res://asset_packs/mossgrove/freeform/styles/deep_crystal.freeform.tres", "rock_tint": Color(0.92, 0.82, 1.0),
		"pack": "mossgrove", "music": "mirror", "boss_hp": 30,
	},
	{
		"key": "Root", "area": "The Root Archives", "subtitle": "Every 'what if', filed forever",
		"color": "#c08a3a", "weather": "wisp_thicket", "parallax": PARALLAX + "07_hanging_root_archives.tscn",
		"background": "sunset_haze", "boss_background": "sunset_haze, moths", "darkness": 0.3,
		"demon": "The Archivist", "title": "The Archivist, Keeper of Regrets", "sin": "Regret", "recipe": "showman", "skin": "archivist",
		"ability": "grapple", "ability_name": "Rootline", "tint": Color(1.0, 0.85, 0.6), "accent": Color(1.0, 0.7, 0.3),
		"rock": "res://asset_packs/sunken_gardens/freeform/styles/garden_limestone.freeform.tres", "rock_tint": Color(0.82, 0.7, 0.56),
		"pack": "gardens", "music": "root", "boss_hp": 40,
	},
	{
		"key": "Hollow", "area": "The Hollow Heart", "subtitle": "The bottom of the Inner Dark",
		"color": "#6a4aa0", "weather": "fog(color=#1a1028, density=0.35), wisps", "parallax": "deep_cavern",
		"background": "void_pulse", "boss_background": "void_pulse", "darkness": 0.45,
		"demon": "The Hollow", "title": "The Hollow", "sin": "Guilt", "recipe": "possessed_duelist", "skin": "hollow",
		"ability": "ground_pound", "ability_name": "Heartfall", "tint": Color(0.75, 0.65, 0.95), "accent": Color(0.7, 0.5, 1.0),
		"rock": "res://asset_packs/mossgrove/freeform/styles/deep_crystal.freeform.tres", "rock_tint": Color(0.62, 0.52, 0.8),
		"pack": "mossgrove", "music": "hollow", "boss_hp": 48,
	},
]

const DAWN := {
	"key": "Dawn", "area": "Dawn", "subtitle": "The last lantern", "color": "#f0b860",
	"weather": "light_shafts(color=Color(1.0, 0.9, 0.7, 0.45)), leaves(color_a=#ffd9a0, color_b=#ffb070, color_c=#fff0d0, leaf_size=4, fall_speed=30)",
	"parallax": PARALLAX + "10_glowmoth_greenhouse.tscn", "background": "holy_light", "music": "dawn",
}

## Enemy kinds met in each level (scene templates of the MDS gameplay kit).
const ENEMIES := [
	["walker", "flyer"],
	["walker", "ambusher", "flyer"],
	["charger", "walker", "turret"],
	["flyer", "ambusher", "walker"],
	["turret", "flyer", "charger"],
	["charger", "ambusher", "turret"],
	["charger", "flyer", "ambusher", "turret", "walker"],
]

static func level(index: int) -> Dictionary:
	return LIST[clampi(index, 0, LIST.size() - 1)]

## The level index an area name belongs to (-1: none, 7: dawn).
static func index_of_area(area: String) -> int:
	for i in LIST.size():
		if LIST[i].area == area:
			return i
	return 7 if area == DAWN.area else -1

static func index_of_demon(demon: String) -> int:
	for i in LIST.size():
		if LIST[i].demon == demon:
			return i
	return -1

static func room_id(index: int, part: String) -> String:
	return "%s_%s" % [LIST[index].key, part] if index < LIST.size() else "Dawn"
