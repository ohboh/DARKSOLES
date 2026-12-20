shader_type canvas_item;
#include "res://game/rendering/shaders/dither_grid.gdshaderinc"
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_nearest;
uniform float parry = 0.0;
uniform float psx_pixel_scale : hint_range(1.0, 8.0, 1.0) = 2.0;
global uniform float visual_mode;
global uniform float layer_mood;
global uniform float bilinear_filter;
const float b[16]=float[16](0.,8.,2.,10.,12.,4.,14.,6.,3.,11.,1.,9.,15.,7.,13.,5.);

vec3 grade_dark_fantasy(vec3 c, float radius, float parry_flash) {
	vec3 graded = c + vec3(0.18, 0.15, 0.12) * parry_flash;
	float luma = dot(graded, vec3(0.30, 0.59, 0.11));
	graded = mix(vec3(luma), graded, 0.86);
	// Subtle split-tone: Gaol cool slate/warm torch, Sump damp slate/pale stone.
	float m = clamp(layer_mood, 0.0, 1.0);
	vec3 shadow_tint = mix(vec3(0.86, 0.92, 1.06), vec3(0.84, 0.91, 0.93), m);
	vec3 highlight_tint = mix(vec3(1.07, 0.99, 0.90), vec3(0.98, 1.00, 0.95), m);
	graded *= mix(shadow_tint, highlight_tint, smoothstep(0.08, 0.65, luma));
	// Moody dark dungeon vignette.
	float vig = 1.0 - smoothstep(0.75, 1.48, radius) * 0.34;
	return clamp(graded * vig, vec3(0.0), vec3(1.0));
}

void fragment(){
	vec2 res=1./SCREEN_PIXEL_SIZE;
	float radius=length((SCREEN_UV-vec2(.5,.55))*res)/(res.x*.5);
	float base_cell = max(1.0, floor(res.x / 540.0 + 0.5));
	if (visual_mode < 0.5) {
		vec3 c=texture(screen,SCREEN_UV).rgb;
		vec2 p=dither_cell(FRAGCOORD.xy, SCREEN_PIXEL_SIZE);
		float ordered=(b[int(mod(p.y,4.))*4+int(mod(p.x,4.))]+.5)/16.;
		vec3 graded = grade_dark_fantasy(c, radius, parry);
		float dither_bias = (ordered - 0.5) / 22.0;
		vec3 psx = floor(clamp(graded + vec3(dither_bias), vec3(0.0), vec3(1.0)) * 24.0 + 0.5) / 24.0;
		COLOR = vec4(psx, 1.0);
	} else if (visual_mode > 2.5) {
		float cell = base_cell * psx_pixel_scale;
		vec2 cell_coord = floor(FRAGCOORD.xy / cell);
		vec3 sc;
		if (visual_mode > 3.5) {
			// TRUE PSX: native 0.65x WorldViewport nearest-upscaled via WorldDisplay, sharing PSX dither grid.
			sc = texture(screen, SCREEN_UV).rgb;
		} else {
			// PSX: full-res render snapped in post (4-tap average when bilinear_filter is ON).
			vec2 snap_uv = (cell_coord + 0.5) * cell * SCREEN_PIXEL_SIZE;
			if (bilinear_filter > 0.5) {
				vec2 q = cell * 0.25 * SCREEN_PIXEL_SIZE;
				sc = (
					texture(screen, snap_uv + vec2(-q.x, -q.y)).rgb +
					texture(screen, snap_uv + vec2(q.x, -q.y)).rgb +
					texture(screen, snap_uv + vec2(-q.x, q.y)).rgb +
					texture(screen, snap_uv + vec2(q.x, q.y)).rgb
				) * 0.25;
			} else {
				sc = texture(screen, snap_uv).rgb;
			}
		}
		vec3 graded = grade_dark_fantasy(sc, radius, parry);
		float ord = (b[int(mod(cell_coord.y, 4.0)) * 4 + int(mod(cell_coord.x, 4.0))] + 0.5) / 16.0;
		float dither_bias = (ord - 0.5) / 15.0;
		vec3 psx = floor(clamp(graded + vec3(dither_bias), vec3(0.0), vec3(1.0)) * 16.0 + 0.5) / 16.0;
		float scan = mix(0.95, 1.0, mod(cell_coord.y, 2.0));
		COLOR = vec4(psx * scan, 1.0);
	} else {
		float cell = base_cell * 2.0;
		vec2 cell_coord = floor(FRAGCOORD.xy / cell);
		vec2 snap_uv = (cell_coord + 0.5) * cell * SCREEN_PIXEL_SIZE;
		vec3 sc = texture(screen, snap_uv).rgb;
		float ord = (b[int(mod(cell_coord.y, 4.0)) * 4 + int(mod(cell_coord.x, 4.0))] + 0.5) / 16.0;
		float shade = 1.0 - smoothstep(0.85, 1.55, radius) * 0.28;
		float luminance = dot(sc, vec3(0.30, 0.59, 0.11));
		bool red = (sc.r - max(sc.g, sc.b)) > 0.18;
		float v = clamp((red ? sc.r : luminance) * shade + parry * 0.22, 0.0, 1.0);
		vec3 tone0 = vec3(0.115, 0.115, 0.120);
		vec3 tone1 = vec3(0.35, 0.35, 0.36);
		vec3 tone2 = vec3(0.64, 0.64, 0.65);
		vec3 tone3 = vec3(0.92, 0.92, 0.90);
		vec3 out_col;
		if (red) {
			float rs = v * 2.0;
			int rl = int(clamp(floor(rs) + step(ord, fract(rs)), 0.0, 2.0));
			out_col = rl == 0 ? tone0 : (rl == 1 ? vec3(0.70, 0.13, 0.12) : vec3(0.95, 0.26, 0.18));
		} else {
			float gs = v * 3.0;
			int gl = int(clamp(floor(gs) + step(ord, fract(gs)), 0.0, 3.0));
			out_col = gl == 0 ? tone0 : (gl == 1 ? tone1 : (gl == 2 ? tone2 : tone3));
		}
		float scan = mix(0.94, 1.0, mod(floor(FRAGCOORD.y), 2.0));
		COLOR = vec4(out_col * scan, 1.0);
	}
}
