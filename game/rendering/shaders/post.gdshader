shader_type canvas_item;
#include "res://game/rendering/shaders/dither_grid.gdshaderinc"
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_nearest;
uniform float parry = 0.0;
global uniform float visual_mode;
const float b[16]=float[16](0.,8.,2.,10.,12.,4.,14.,6.,3.,11.,1.,9.,15.,7.,13.,5.);
void fragment(){
	vec3 c=texture(screen,SCREEN_UV).rgb;
	vec2 res=1./SCREEN_PIXEL_SIZE;
	float radius=length((SCREEN_UV-vec2(.5,.55))*res)/(res.x*.5);
	vec2 p=dither_cell(FRAGCOORD.xy, SCREEN_PIXEL_SIZE);
	float ordered=(b[int(mod(p.y,4.))*4+int(mod(p.x,4.))]+.5)/16.;
	if (visual_mode < 0.5) {
		vec3 graded = c + vec3(0.18, 0.15, 0.12) * parry;
		float luma = dot(graded, vec3(0.30, 0.59, 0.11));
		graded = mix(vec3(luma), graded, 0.86);
		// Subtle split-tone: cool deep slate shadows, warm torchlit highlights.
		vec3 shadow_tint = vec3(0.86, 0.92, 1.06);
		vec3 highlight_tint = vec3(1.07, 0.99, 0.90);
		graded *= mix(shadow_tint, highlight_tint, smoothstep(0.08, 0.65, luma));
		// Moody dark dungeon vignette.
		float vig = 1.0 - smoothstep(0.62, 1.38, radius) * 0.52;
		graded = clamp(graded * vig, vec3(0.0), vec3(1.0));
		// Authentic PS1 15-bit style ordered Bayer dithering + gentle color-depth banding.
		float dither_bias = (ordered - 0.5) / 22.0;
		vec3 psx = floor(clamp(graded + vec3(dither_bias), vec3(0.0), vec3(1.0)) * 24.0 + 0.5) / 24.0;
		COLOR = vec4(psx, 1.0);
	} else {
		float shade=1.-smoothstep(.78,1.45,radius)*.5;
		float luminance=dot(c,vec3(.30,.59,.11));
		bool red=c.r-max(c.g,c.b)>.21;
		float value=pow(clamp(red?c.r:luminance,0.,1.),1.27)*shade+parry*.17;
		float grit=fract(52.9829189*fract(dot(p,vec2(.06711056,.00583715))));
		float threshold=ordered+(grit-.5)*.035;
		vec3 ink=vec3(0.);
		vec3 chalk=vec3(1.);
		COLOR=vec4(value*.78>threshold?(red?vec3(1.,0.,0.):chalk):ink,1.);
	}
}
