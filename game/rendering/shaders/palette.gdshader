shader_type canvas_item;
uniform sampler2D composed : hint_screen_texture, repeat_disable, filter_nearest;
uniform bool menu = false;
void fragment() {
	vec3 pixel = texture(composed, SCREEN_UV).rgb;
	bool is_red = (pixel.r - max(pixel.g, pixel.b)) > 0.15;
	if (is_red && !(menu && max(pixel.g, pixel.b) > 0.20)) {
		COLOR = vec4(pixel, 1.0);
	} else if (max(pixel.r, max(pixel.g, pixel.b)) < 0.02) {
		COLOR = vec4(0.115, 0.115, 0.120, 1.0);
	} else {
		COLOR = vec4(min(pixel, vec3(0.92, 0.92, 0.90)), 1.0);
	}
}

