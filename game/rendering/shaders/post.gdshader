shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_nearest;
#define POST_SOURCE screen
#include "res://game/rendering/shaders/post_body.gdshaderinc"
