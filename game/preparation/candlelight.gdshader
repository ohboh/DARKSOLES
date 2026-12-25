shader_type canvas_item;
render_mode unshaded, blend_disabled;
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest, repeat_disable;
void fragment(){
	vec2 uv = SCREEN_UV;
	vec2 p = floor(uv * vec2(324.,702.));
	vec3 c = texture(screen_tex,(p+0.5)/vec2(324.,702.)).rgb;
	vec2 r = (uv - vec2(0.5,0.48)) * vec2(1.1,1.85);
	float falloff = 1.0 - smoothstep(0.35,0.93,length(r));
	float grain = fract(52.982 * fract(dot(p,vec2(0.06711,0.005837))));
	c = floor(max(c * falloff,vec3(0.0))*23.0 + grain)/23.0;
	COLOR = vec4(c,1.);
}
