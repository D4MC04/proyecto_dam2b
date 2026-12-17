// Rayos de luz que salen de detrás de la caja de un aviso de desbloqueo y giran despacio.
// Va en un ColorRect que tapa el área de juego, encima del oscurecido y debajo del marco, y solo pinta
// por fuera de la caja. Todo se calcula sobre la rejilla de píxeles de juego (1 px = 1 píxel del viewport
// de 960x540) y la luz se apaga a escalones, sin suavizado. Lo mueve UnlockRays.gd.
shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

// Tamaño del rectángulo en píxeles de juego.
uniform vec2 rect_size = vec2(704.0, 540.0);
// Caja del aviso dentro del rectángulo (posición y tamaño), en píxeles de juego.
uniform vec4 box = vec4(114.0, 92.0, 476.0, 355.0);
// Recorte en diagonal de sus esquinas de arriba a la izquierda y de abajo a la derecha.
uniform float clip = 7.0;
uniform vec4 accent_color : source_color = vec4(0.251, 0.878, 0.941, 1.0);
uniform vec4 light_color : source_color = vec4(0.745, 0.98, 1.0, 1.0);
// Giro, de 0 a 1: lo que avanza cada abanico hasta que un rayo ocupa el sitio del siguiente (cierra el bucle).
uniform float turn = 0.0;
// Cuánto han salido los rayos (0 nada, 1 del todo) y fogonazo de la entrada (1 al salir, 0 después).
uniform float grow : hint_range(0.0, 1.0) = 1.0;
uniform float flash : hint_range(0.0, 1.0) = 0.0;

// Abanico ancho, en el acento, y abanico fino, claro y girando al revés: número de rayos, parte de su
// hueco que ocupa cada uno, alcance en píxeles desde la caja y brillo.
const float WIDE_COUNT = 16.0;
const float WIDE_FILL = 0.42;
const float WIDE_REACH = 92.0;
const float WIDE_LIGHT = 0.6;
const float WIDE_FLASH = 0.3;
const float THIN_COUNT = 20.0;
const float THIN_FILL = 0.16;
const float THIN_REACH = 70.0;
const float THIN_LIGHT = 0.35;
// Cómo se apaga un rayo con la distancia y en cuántos escalones.
const float FALLOFF = 1.3;
const float RAY_STEPS = 12.0;
// Resplandor fijo pegado a la caja.
const float HALO_REACH = 14.0;
const float HALO_STEPS = 5.0;
const float HALO_LIGHT = 0.35;
// Cuánto tapa la luz lo de detrás: así no quema las rocas del mapa.
const float COVER = 0.75;

float stepped(float value, float count) {
	return floor(clamp(value, 0.0, 1.0) * count + 0.5) / count;
}

// 1 dentro de un rayo del abanico, 0 entre dos rayos.
float fan(vec2 from_center, float count, float fan_turn, float fill) {
	float angle = atan(from_center.y, from_center.x) / TAU * count + fan_turn;
	return step(abs(fract(angle) - 0.5), fill * 0.5);
}

// Brillo de un rayo a `distance_px` de la caja.
float fade(float distance_px, float reach) {
	return stepped(pow(max(1.0 - distance_px / (reach * grow + 0.01), 0.0), FALLOFF), RAY_STEPS);
}

void fragment() {
	vec2 px = floor(UV * rect_size);
	// Píxeles hasta la caja por cada lado (positivo, por fuera), también en las esquinas recortadas.
	vec2 before = box.xy - px;
	vec2 after = px - (box.xy + box.zw - 1.0);
	float outside = max(max(before.x, before.y), max(after.x, after.y));
	outside = max(outside, clip + max(before.x + before.y, after.x + after.y));
	vec3 light = vec3(0.0);
	if (outside >= 1.0) {
		// Distancia redonda, para que los rayos de las esquinas no acaben en cuadrado.
		vec2 nearest = clamp(px, box.xy, box.xy + box.zw - 1.0);
		float distance_px = max(outside, floor(length(px - nearest)));
		vec2 from_center = px + 0.5 - (box.xy + box.zw * 0.5);
		light += accent_color.rgb * fan(from_center, WIDE_COUNT, -turn, WIDE_FILL)
				* fade(distance_px, WIDE_REACH) * (WIDE_LIGHT + WIDE_FLASH * flash);
		light += light_color.rgb * fan(from_center, THIN_COUNT, turn, THIN_FILL)
				* fade(distance_px, THIN_REACH) * THIN_LIGHT;
		light += accent_color.rgb * stepped(1.0 - distance_px / HALO_REACH, HALO_STEPS) * HALO_LIGHT;
		light = min(light, vec3(1.0));
	}
	COLOR = vec4(light, max(light.r, max(light.g, light.b)) * COVER);
}
