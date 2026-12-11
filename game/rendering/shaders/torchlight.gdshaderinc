global uniform vec3 torch_0;
global uniform vec3 torch_1;
global uniform vec3 torch_2;
global uniform vec3 torch_3;
global uniform vec3 torch_4;
global uniform vec3 torch_5;
global uniform vec3 torch_6;
global uniform vec3 torch_7;
global uniform vec3 torch_8;
global uniform vec3 torch_9;
global uniform vec3 torch_10;
global uniform vec3 torch_11;

float pool(vec3 point, vec3 center, float radius) {
	vec3 offset = point - center;
	float falloff = max(0.0, 1.0 - dot(offset, offset) / (radius * radius));
	return falloff * falloff;
}

float illumination(vec3 point, vec3 eye, float time) {
	float torch = max(pool(point, torch_0, 3.8), pool(point, torch_1, 3.8));
	torch = max(torch, max(pool(point, torch_2, 3.8), pool(point, torch_3, 3.8)));
	torch = max(torch, max(pool(point, torch_4, 3.8), pool(point, torch_5, 3.8)));
	torch = max(torch, max(pool(point, torch_6, 3.8), pool(point, torch_7, 3.8)));
	torch = max(torch, max(pool(point, torch_8, 3.8), pool(point, torch_9, 3.8)));
	torch = max(torch, max(pool(point, torch_10, 3.8), pool(point, torch_11, 3.8)));
	float flicker = 0.94 + 0.06 * sin(time * 13.0) * sin(time * 7.3);
	return 0.85 * torch * flicker + 0.60 * pool(point, eye, 12.5);
}

