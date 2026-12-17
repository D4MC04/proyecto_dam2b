shader_type canvas_item;

// Parte de una textura (screen_texture, de un SubViewport: la Navedex o la consola de opciones de
// cerca) recortada con `crop` y llevada a un trapecio. La usa TiltedScreen: la pantalla de la tablet de
// la oficina y, durante el zoom, el panel de cerca que se endereza (como la mesa del radar). Va en un
// ColorRect del tamaño de la caja del trapecio; fuera del trapecio, transparente.
// El reparto no tiene por qué ser parejo: cuatro líneas verticales (en la fila de arriba `top_knots`
// y en la de abajo `bottom_knots`, en píxeles del ColorRect) y cuatro horizontales (`v_knots`) caen en
// las de la textura `src_u` y `src_v` (de 0 a 1 dentro de `crop`), y entre ellas se estira en lineal.
// Así la pantalla del panel cae justo en la de la tablet y su contorno en el de la tablet a la vez.

uniform vec2 rect_size;
uniform vec4 top_knots;
uniform vec4 bottom_knots;
uniform vec4 v_knots;
uniform vec4 src_u = vec4(0.0, 0.333333, 0.666667, 1.0);
uniform vec4 src_v = vec4(0.0, 0.333333, 0.666667, 1.0);
uniform sampler2D screen_texture : filter_linear, repeat_disable, hint_default_transparent;
// Parte de la textura que se enseña (x, y, ancho, alto en UV).
uniform vec4 crop = vec4(0.0, 0.0, 1.0, 1.0);

// `x` entre las líneas `k` llevado a las de `s`, en lineal entre cada dos.
float piece(float x, vec4 k, vec4 s) {
	if (x < k.y) {
		return mix(s.x, s.y, (x - k.x) / max(k.y - k.x, 0.0001));
	}
	if (x < k.z) {
		return mix(s.y, s.z, (x - k.y) / max(k.z - k.y, 0.0001));
	}
	return mix(s.z, s.w, (x - k.z) / max(k.w - k.z, 0.0001));
}

// Muestras por eje al reducir: la textura es más grande que donde se pinta (la tablet de la oficina, a
// menos de un cuarto), y con una sola muestra las letras y los contornos se rompen.
const int TAPS = 4;

void fragment() {
	vec2 p = UV * rect_size;
	vec4 row = mix(top_knots, bottom_knots, p.y / rect_size.y);
	vec2 uv = crop.xy + vec2(piece(p.x, row, src_u), piece(p.y, v_knots, src_v)) * crop.zw;
	// Lo que abarca este píxel en la textura, sin pasar de lo que ya cubre el filtro lineal: a 1:1 o
	// más grande, una muestra (nítido); al reducir, la media de TAPS x TAPS repartidas por ese trozo.
	vec2 texels = vec2(textureSize(screen_texture, 0));
	vec2 dx = dFdx(uv);
	vec2 dy = dFdy(uv);
	float footprint = max(length(dx * texels), length(dy * texels));
	float spread = max(0.0, 1.0 - 1.0 / max(footprint, 1.0));
	vec4 c = vec4(0.0);
	for (int i = 0; i < TAPS; i++) {
		for (int j = 0; j < TAPS; j++) {
			vec2 at = (vec2(float(i), float(j)) + 0.5) / float(TAPS) - 0.5;
			c += texture(screen_texture, uv + (at.x * dx + at.y * dy) * spread);
		}
	}
	c /= float(TAPS * TAPS);
	COLOR = (p.x < row.x || p.x > row.w) ? vec4(0.0) : c;
}
