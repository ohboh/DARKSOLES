uniform bool poisoned = false;
uniform float heavy_rim = 0.0;
uniform float retreat_fade = 0.0;
uniform float hit_flash = 0.0;
uniform float burn_amount = 0.0;
uniform float hue_shift = 0.0;
uniform float brightness : hint_range(0.1, 2.0) = 1.0;
uniform float sprite_gamma : hint_range(0.5, 2.5) = 1.0;
uniform float outline_width : hint_range(1.,10.) = 4.;
global uniform float visual_mode;
varying vec3 point;
void vertex(){point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment() {
	vec3 ink = texture(illustration, UV).rgb;
	vec3 display_ink = poisoned ? ink * vec3(0.62, 1.45, 0.65) : ink;
	if (abs(hue_shift) > 0.001) {
		const vec3 k = vec3(0.57735027);
		float cos_a = cos(hue_shift);
		display_ink = max(display_ink * cos_a + cross(k, display_ink) * sin(hue_shift) + k * dot(k, display_ink) * (1.0 - cos_a), vec3(0.0));
	}
	float value = dot(ink, vec3(0.30, 0.59, 0.11));
	display_ink = pow(max(display_ink, vec3(0.0)), vec3(sprite_gamma)) * brightness;
	float ink_value = pow(max(value, 0.0), sprite_gamma) * brightness;
	vec2 radius_uv=min(fwidth(UV)*outline_width*VIEWPORT_SIZE.x/540.,vec2(.025));
	if (retreat_fade > 0.0) {
		vec2 cell = floor(FRAGCOORD.xy / max(1.0, floor(VIEWPORT_SIZE.x / 540.0 + 0.5)));
		float grain = fract(52.9829189 * fract(dot(cell, vec2(0.06711056, 0.00583715))));
		if (grain < retreat_fade) { discard; }
	}
	if (value < .048) {
		if (visual_mode < 0.5 || visual_mode > 2.5) {
			// Fast 8-tap silhouette check for PSX & Dark Fantasy modes.
			bool inner_hit = false;
			for (int i = 0; i < 8; i++) {
				float angle = float(i) * TAU / 8.0;
				vec2 offset = vec2(cos(angle), sin(angle)) * radius_uv * 0.5;
				float inner = dot(texture(illustration, UV + offset).rgb, vec3(.30, .59, .11));
				if (inner >= .048) {
					inner_hit = true;
					break;
				}
			}
			if (!inner_hit) { discard; }
			vec3 burn_rim = mix(vec3(0.95, 0.24, 0.02), vec3(1.0, 0.72, 0.16), 0.5 + 0.5 * sin(TIME * 16.0 + UV.y * 12.0)) * burn_amount;
			ALBEDO = heavy_rim > 0.0 ? vec3(0.95, 0.12, 0.08) * heavy_rim : (burn_amount > 0.01 ? burn_rim : vec3(0.015, 0.015, 0.025));
		} else {
			// Expand the keyed silhouette outward, preserving the illustrated bones and fingers.
			bool border=false;
			bool inner_hit=false;
			float rim=0.0;
			for (int i=0;i<12;i++) {
				float angle=float(i)*TAU/12.;
				vec2 offset=vec2(cos(angle),sin(angle))*radius_uv;
				float edge=dot(texture(illustration,UV+offset).rgb,vec3(.30,.59,.11));
				float inner=dot(texture(illustration,UV+.5*offset).rgb,vec3(.30,.59,.11));
				if(max(edge,inner)>=.048){
					border=true;
					if(inner >= .048){
						inner_hit=true;
						rim = heavy_rim;
					}
					if(heavy_rim == 0.0 || inner >= .048){
						break;
					}
				}
			}
			if(!border){discard;}
			if (visual_mode > 1.5) {
				if (heavy_rim > 0.0 && inner_hit) {
					ALBEDO = vec3(0.95, 0.12, 0.08) * heavy_rim;
				} else if (burn_amount > 0.01 && inner_hit) {
					ALBEDO = mix(vec3(0.95, 0.24, 0.02), vec3(1.0, 0.72, 0.16), 0.5 + 0.5 * sin(TIME * 16.0 + UV.y * 12.0)) * burn_amount;
				} else {
					discard;
				}
			} else {
				ALBEDO=vec3(rim,0.,0.);
			}
		}
	} else if (visual_mode < 0.5 || visual_mode > 2.5) {
		vec3 df_light = dark_fantasy_light(point, CAMERA_POSITION_WORLD, TIME) * 1.15 + vec3(0.14, 0.13, 0.15);
		vec3 sprite_col = mix(display_ink, sqrt(max(display_ink, vec3(0.0))), 0.16) * df_light;
		vec3 lit = mix(sprite_col, vec3(1.0), hit_flash);
		if (burn_amount > 0.01) {
			float burn_flicker = 0.65 + 0.35 * sin(TIME * 14.0 + UV.x * 11.0 - UV.y * 9.0);
			float burn_grad = smoothstep(0.05, 0.95, UV.y);
			lit += vec3(1.0, 0.42, 0.06) * burn_amount * burn_flicker * (0.18 + 0.38 * burn_grad);
		}
		ALBEDO = clamp(dark_fantasy_fog(lit, point, CAMERA_POSITION_WORLD, TIME), vec3(0.0), vec3(1.2));
	} else if (visual_mode > 1.5) {
		float light = illumination(point, CAMERA_POSITION_WORLD, TIME);
		vec3 lit = mix(display_ink, vec3(1.0), hit_flash) * clamp(light * 1.15 + 0.38, 0.38, 1.25);
		if (burn_amount > 0.01) {
			float burn_flicker = 0.65 + 0.35 * sin(TIME * 14.0 + UV.x * 11.0 - UV.y * 9.0);
			float burn_grad = smoothstep(0.05, 0.95, UV.y);
			lit += vec3(1.0, 0.42, 0.06) * burn_amount * burn_flicker * (0.18 + 0.38 * burn_grad);
		}
		ALBEDO = lit;
	} else {
		float light = illumination(point, CAMERA_POSITION_WORLD, TIME);
		ALBEDO=mix(vec3(pow(ink_value,.75)),vec3(1.),hit_flash)*min(1.,1.45*light);
	}
}
