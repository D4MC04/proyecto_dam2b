shader_type canvas_item;

// Giro limpio del pixel art (cañones y naves que giran el sprite).
// Girado, cada texel se pinta de un color plano y solo en la franja de 1 píxel de pantalla entre dos
// texels se mezclan: sin píxeles sueltos ni dientes, y sin emborronar. Bilineal a mano, así no depende
// del filtro del nodo (sigue en nearest). Sin girar (0°, 90°, 180°, 270°) se pinta como siempre, en nearest.

varying flat float rotated;
// Color del vértice (modulate incluido). En el fragment COLOR ya viene multiplicado por la textura.
varying vec4 vertex_color;

// TEXTURE no se puede pasar a una función: se lee en fragment() y aquí solo se ajusta.
ivec2 inside(ivec2 texel, ivec4 bounds) {
	return clamp(texel, bounds.xy, bounds.zw - 1);
}

// Fuera del frame cuenta como transparente. Premultiplicado: el negro de los píxeles transparentes
// no oscurece el borde.
vec4 premultiply(vec4 color, ivec2 texel, ivec4 bounds) {
	if (texel.x < bounds.x || texel.y < bounds.y || texel.x >= bounds.z || texel.y >= bounds.w) {
		return vec4(0.0);
	}
	return vec4(color.rgb * color.a, color.a);
}

void vertex() {
	vec2 axis = MODEL_MATRIX[0].xy;
	rotated = abs(axis.x * axis.y) > 0.0001 ? 1.0 : 0.0;
	vertex_color = COLOR;
}

void fragment() {
	// Sin girar, COLOR se queda como viene: el mismo resultado que sin shader.
	if (rotated > 0.5) {
		vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
		// Límites del frame dentro del atlas: no se mezcla con el frame de al lado.
		vec2 region_min = REGION_RECT.xy * size;
		ivec4 bounds = ivec4(ivec2(round(region_min)), ivec2(round(region_min + REGION_RECT.zw * size)));
		vec2 pixel = UV * size;
		vec2 width = max(fwidth(pixel), vec2(0.0001));
		vec2 seam = floor(pixel + 0.5);
		vec2 sample_point = seam + clamp((pixel - seam) / width, -0.5, 0.5) - 0.5;
		ivec2 base = ivec2(floor(sample_point));
		vec2 weight = sample_point - floor(sample_point);
		ivec2 t00 = base;
		ivec2 t10 = base + ivec2(1, 0);
		ivec2 t01 = base + ivec2(0, 1);
		ivec2 t11 = base + ivec2(1, 1);
		vec4 c00 = premultiply(texelFetch(TEXTURE, inside(t00, bounds), 0), t00, bounds);
		vec4 c10 = premultiply(texelFetch(TEXTURE, inside(t10, bounds), 0), t10, bounds);
		vec4 c01 = premultiply(texelFetch(TEXTURE, inside(t01, bounds), 0), t01, bounds);
		vec4 c11 = premultiply(texelFetch(TEXTURE, inside(t11, bounds), 0), t11, bounds);
		vec4 top = mix(c00, c10, weight.x);
		vec4 bottom = mix(c01, c11, weight.x);
		vec4 sum = mix(top, bottom, weight.y);
		COLOR = (sum.a > 0.0 ? vec4(sum.rgb / sum.a, sum.a) : vec4(0.0)) * vertex_color;
	}
}
