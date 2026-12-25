shader_type spatial;
render_mode unshaded, cull_disabled;

uniform vec4 metal_color : source_color = vec4(0.2, 0.2, 0.2, 1.0);
uniform float metallic : hint_range(0.0, 1.0) = 1.0;
uniform float roughness : hint_range(0.0, 1.0) = 0.5;
global uniform float visual_mode;

void vertex() {
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	if (visual_mode > 2.5 && clip.w > 0.05) {
		vec2 snap_grid = vec2(270.0 * 0.56, 585.0 * 0.42) * 0.5;
		clip.xy = floor(clip.xy / clip.w * snap_grid + 0.5) / snap_grid * clip.w;
	}
	POSITION = clip;
}

void fragment() {
	vec3 normal = normalize(NORMAL);
	vec3 view_dir = normalize(VIEW);
	vec3 light_dir = normalize(vec3(-0.35, 0.55, 0.75));
	vec3 half_dir = normalize(light_dir + view_dir);
	float diffuse = max(0.0, dot(normal, light_dir));
	float smoothness = 1.0 - clamp(roughness, 0.0, 1.0);
	float specular_power = mix(10.0, 96.0, smoothness);
	float specular = pow(max(0.0, dot(normal, half_dir)), specular_power);
	float fresnel = pow(1.0 - max(0.0, dot(normal, view_dir)), 5.0);
	vec3 base = metal_color.rgb;
	vec3 shaded = base * (0.28 + diffuse * 0.7);
	shaded += metallic * base * (specular * (0.35 + smoothness * 1.3) + fresnel * 0.55);
	if (visual_mode > 0.5 && visual_mode < 1.5) {
		float value = dot(shaded, vec3(0.3, 0.59, 0.11));
		ALBEDO = vec3(step(0.33, value));
	} else if (visual_mode > 1.5 && visual_mode < 2.5) {
		ALBEDO = base * (0.65 + diffuse * 0.45) + vec3(specular * metallic * 0.35);
	} else {
		ALBEDO = clamp(shaded, vec3(0.0), vec3(1.0));
	}
}
