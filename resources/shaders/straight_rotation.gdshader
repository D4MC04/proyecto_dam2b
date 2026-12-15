shader_type canvas_item;

// Giro limpio para cañones de tramos rectos (la Minigun): como smooth_rotation, pero además recorta a
// línea recta las escaleras de 45° del dibujo, que girado se verían como dientes. Cada píxel de pantalla es
// la media de 16 puntos (premultiplicada). Sin girar se pinta como siempre, en nearest.

varying flat float rotated;
// Color del vértice (modulate incluido). En el fragment COLOR ya viene multiplicado por la textura.
varying vec4 vertex_color;

void vertex() {
	vec2 axis = MODEL_MATRIX[0].xy;
	rotated = abs(axis.x * axis.y) > 0.0001 ? 1.0 : 0.0;
	vertex_color = COLOR;
}

void fragment() {
	// Sin girar, COLOR se queda como viene: el mismo resultado que sin shader.
	if (rotated > 0.5) {
		vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
		// Límites del frame dentro del atlas: fuera cuenta como transparente.
		ivec2 lo = ivec2(round(REGION_RECT.xy * size));
		ivec2 hi = ivec2(round((REGION_RECT.xy + REGION_RECT.zw) * size));
		vec2 pixel = UV * size;
		vec2 dx = dFdx(pixel);
		vec2 dy = dFdy(pixel);
		vec4 sum = vec4(0.0);
		for (int i = 0; i < 16; i++) {
			vec2 at = pixel + dx * ((float(i % 4) + 0.5) / 4.0 - 0.5) + dy * ((float(i / 4) + 0.5) / 4.0 - 0.5);
			ivec2 t = ivec2(floor(at));
			vec2 f = at - floor(at) - 0.5;
			// Vecinos del lado del texel en el que cae el punto, y sus opuestos.
			ivec2 sx = ivec2(f.x < 0.0 ? -1 : 1, 0);
			ivec2 sy = ivec2(0, f.y < 0.0 ? -1 : 1);
			ivec2 n[7] = {t, t + sx, t + sy, t + sx - sy, t + sy - sx, t - sx, t - sy};
			vec4 c[7];
			for (int k = 0; k < 7; k++) {
				bool inside = all(greaterThanEqual(n[k], lo)) && all(lessThan(n[k], hi));
				vec4 s = inside ? texelFetch(TEXTURE, n[k], 0) : vec4(0.0);
				c[k] = vec4(s.rgb * s.a, s.a);
			}
			// Esquina de una escalera: los dos vecinos de fuera son iguales y el texel sigue en diagonal.
			bool corner = abs(f.x) + abs(f.y) > 0.5 && c[1] == c[2] && c[1] != c[0] && (c[3] == c[0] || c[4] == c[0]) && c[5] != c[1] && c[6] != c[1];
			sum += corner ? c[1] : c[0];
		}
		sum /= 16.0;
		COLOR = (sum.a > 0.0 ? vec4(sum.rgb / sum.a, sum.a) : vec4(0.0)) * vertex_color;
	}
}
