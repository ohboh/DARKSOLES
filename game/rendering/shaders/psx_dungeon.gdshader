shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://game/rendering/shaders/torchlight.gdshaderinc"

uniform sampler2D atlas : source_color, filter_nearest, repeat_enable, hint_default_white;
uniform sampler2D detail_atlas : source_color, filter_nearest, repeat_enable, hint_default_white;
#include "res://game/rendering/shaders/psx_dungeon_body.gdshaderinc"
