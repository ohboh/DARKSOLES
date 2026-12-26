## Separate pages with --- on its own line. Separate variations with ===.
## Braced words like {price} are filled in when the encounter starts.
extends Resource

const PAGE := "\n---\n"
const VARIANT := "\n===\n"

# Preserve the gap below the text when a longer page wraps onto extra lines.
static func place_stats(label: Label, stats: Label):
	var extra := maxf(0.0, label.get_minimum_size().y - label.get_parent_control().size.y * 0.055)
	stats.offset_top = extra
	stats.offset_bottom = extra

func variants(cue: String) -> PackedStringArray:
	var text: String = get(cue)
	return text.replace("\r", "").split(VARIANT)

func read(cue: String, values := {}, index := -1) -> String:
	var pool := variants(cue)
	var slot := index % pool.size() if index >= 0 else (randi_range(0, pool.size()-1) if pool.size() > 1 else 0)
	return pool[slot].format(values)

func cues() -> PackedStringArray:
	var keys := PackedStringArray()
	for prop in get_property_list():
		if prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and prop.type == TYPE_STRING and prop.usage & PROPERTY_USAGE_EDITOR:
			keys.append(prop.name)
	return keys
