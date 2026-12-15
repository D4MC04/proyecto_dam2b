shader_type canvas_item;

// Panel de cerca en marcha (la Navedex o la consola de opciones) mientras MainMenu se acerca a su
// objeto de la oficina: screen_texture es CloseUpViewport, donde se pinta el panel, recortada con
// `crop` a su caja de frente y estirada a un trapecio que se endereza con el zoom (como la mesa del
// radar). Va en un ColorRect del tamaño de la caja del trapecio; fuera del trapecio, transparente.

uniform vec2 rect_size;
// Extremos del trapecio, en píxeles del ColorRect: arriba (izquierda, derecha) y abajo.
uniform vec2 top_span;
uniform vec2 bottom_span;
uniform sampler2D screen_texture : filter_linear, repeat_disable, hint_default_transparent;
// Parte de la textura que se enseña (x, y, ancho, alto en UV).
uniform vec4 crop = vec4(0.0, 0.0, 1.0, 1.0);

void fragment() {
	vec2 p = UV * rect_size;
	float v = p.y / rect_size.y;
	float xl = mix(top_span.x, bottom_span.x, v);
	float xr = mix(top_span.y, bottom_span.y, v);
	float u = (p.x - xl) / (xr - xl);
	if (u < 0.0 || u > 1.0) {
		COLOR = vec4(0.0);
	} else {
		COLOR = texture(screen_texture, crop.xy + vec2(u, v) * crop.zw);
	}
}
