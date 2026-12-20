shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D atlas : source_color, filter_nearest, repeat_enable, hint_default_white;
#include "res://game/rendering/shaders/preview_body.gdshaderinc"
