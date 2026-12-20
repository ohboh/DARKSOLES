shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://game/rendering/shaders/torchlight.gdshaderinc"
uniform sampler2D illustration : source_color, filter_nearest;
#include "res://game/rendering/shaders/illustration_body.gdshaderinc"
