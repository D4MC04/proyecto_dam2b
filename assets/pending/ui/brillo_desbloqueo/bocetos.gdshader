// Bocetos del brillo de los avisos de desbloqueo: luz por fuera de la caja, en píxeles de juego.
shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform int mode = 1;
uniform vec2 rect_size = vec2(704.0, 540.0);
// Caja del aviso (posición y tamaño) en píxeles de juego y recorte de sus dos esquinas.
uniform vec4 box = vec4(100.0, 100.0, 400.0, 300.0);
uniform float clip = 7.0;
uniform vec4 accent : source_color = vec4(0.25, 0.88, 0.94, 1.0);
uniform vec4 light : source_color = vec4(0.75, 0.98, 1.0, 1.0);
// Segundos desde que sale el aviso.
uniform float t = 0.0;

float hash(float n) {
	return fract(sin(n * 12.9898 + 4.137) * 43758.5453);
}

float ease_out(float x) {
	x = clamp(x, 0.0, 1.0);
	return 1.0 - pow(1.0 - x, 3.0);
}

// Anillo de la caja en el que cae el píxel: 1 el pegado por fuera, 2 el siguiente... <= 0, dentro.
float ring(vec2 p) {
	vec2 a = box.xy - p;
	vec2 b = p - (box.xy + box.zw - 1.0);
	float d = max(max(a.x, a.y), max(b.x, b.y));
	d = max(d, clip + a.x + a.y);
	d = max(d, clip + b.x + b.y);
	return d;
}

float steps(float v, float n) {
	return floor(clamp(v, 0.0, 1.0) * n + 0.5) / n;
}

// --- 1: rayos que giran detrás de la caja ---
float wedge(vec2 v, float count, float turn, float width) {
	float a = atan(v.y, v.x) / TAU * count + turn;
	return step(abs(fract(a) - 0.5), width * 0.5);
}

vec4 rays(vec2 p, float d) {
	vec2 v = p + 0.5 - (box.xy + box.zw * 0.5);
	vec2 q = clamp(p, box.xy, box.xy + box.zw - 1.0);
	float e = max(d, floor(length(p - q)));
	float grow = ease_out(t / 0.45);
	float flash = 1.0 - clamp(t / 0.7, 0.0, 1.0);
	float wide = wedge(v, 16.0, -t / 4.0, 0.42) * steps(pow(max(1.0 - e / (92.0 * grow + 0.01), 0.0), 1.3), 12.0);
	float thin = wedge(v, 20.0, t / 4.0, 0.16) * steps(pow(max(1.0 - e / (70.0 * grow + 0.01), 0.0), 1.3), 12.0);
	float halo = steps(1.0 - e / 14.0, 5.0);
	vec3 c = accent.rgb * wide * (0.6 + 0.3 * flash) + light.rgb * thin * 0.35;
	c += accent.rgb * halo * 0.35;
	return vec4(c, 1.0);
}

// --- 2: dos luces que recorren el marco ---
float perimeter() {
	return 2.0 * (box.z + box.w);
}

// Punto del contorno más cercano, medido a lo largo del marco desde la esquina de arriba a la izquierda.
float along(vec2 p) {
	vec2 q = clamp(p - box.xy, vec2(0.0), box.zw);
	float l = q.x, r = box.z - q.x, u = q.y, b = box.w - q.y;
	float m = min(min(l, r), min(u, b));
	if (m == u) return q.x;
	if (m == r) return box.z + q.y;
	if (m == b) return box.z + box.w + (box.z - q.x);
	return 2.0 * box.z + box.w + (box.w - q.y);
}

vec2 on_frame(float s, out vec2 normal) {
	s = mod(s, perimeter());
	if (s < box.z) { normal = vec2(0.0, -1.0); return box.xy + vec2(s, 0.0); }
	s -= box.z;
	if (s < box.w) { normal = vec2(1.0, 0.0); return box.xy + vec2(box.z, s); }
	s -= box.w;
	if (s < box.z) { normal = vec2(0.0, 1.0); return box.xy + vec2(box.z - s, box.w); }
	s -= box.z;
	normal = vec2(-1.0, 0.0);
	return box.xy + vec2(0.0, box.w - s);
}

vec4 runner(vec2 p, float d) {
	const float LAP = 4.0;
	float per = perimeter();
	vec2 q = clamp(p, box.xy, box.xy + box.zw - 1.0);
	float e = max(d, length(p - q));
	float speed = per / LAP;
	// Distancia por detrás de la luz más cercana (hay dos, opuestas).
	float behind = mod(t * speed - along(p), per * 0.5);
	float ahead = per * 0.5 - behind;
	float tail = per * 0.36;
	// Por delante de la cabeza la luz acaba en redondo; por detrás se va estrechando.
	bool front = ahead < behind;
	float power = front ? 1.0 : pow(clamp(1.0 - behind / tail, 0.0, 1.0), 1.4);
	float reach = length(vec2(front ? ahead : 0.0, e));
	float start = ease_out(t / 0.3);
	float halo = pow(max(1.0 - reach / (6.0 + 24.0 * power), 0.0), 1.4);
	vec3 c = accent.rgb * steps(halo * power, 12.0) * 0.95 * start;
	float head = clamp(1.0 - length(vec2(min(behind, ahead), e)) / 20.0, 0.0, 1.0);
	c += light.rgb * steps(head * head, 8.0) * 0.8 * start;
	if (front) power = clamp(1.0 - ahead / 10.0, 0.0, 1.0);
	// Línea de luz pegada al marco, casi blanca en la cabeza.
	if (d <= 2.0) {
		c += mix(accent.rgb, light.rgb, steps(power, 4.0)) * steps(power, 8.0) * start;
	}
	// Resplandor fijo y fogonazo al salir.
	float flash = 1.0 - clamp(t / 0.6, 0.0, 1.0);
	c += accent.rgb * steps(1.0 - e / (9.0 + 22.0 * flash), 4.0) * (0.22 + 0.55 * flash);
	// Chispas que suelta la luz y se alejan del marco.
	for (int i = 0; i < 44; i++) {
		float fi = float(i);
		float born = fi / 44.0 * LAP;
		float age = mod(t - born, LAP);
		float life = 0.55 + 0.5 * hash(fi);
		if (age > life || age > t) continue;
		vec2 n;
		float s = born * speed + (i % 2 == 0 ? 0.0 : per * 0.5);
		vec2 o = on_frame(s, n);
		vec2 tan_dir = vec2(-n.y, n.x);
		float k = ease_out(age / life);
		vec2 at = floor(o + n * (3.0 + k * (14.0 + 30.0 * hash(fi + 50.0))) + tan_dir * k * 26.0 * hash(fi + 90.0));
		float size = age < life * 0.5 ? 2.0 : 1.0;
		vec2 r = p - at;
		if (r.x >= 0.0 && r.y >= 0.0 && r.x < size && r.y < size) {
			c += mix(light.rgb, accent.rgb, age / life) * steps(1.0 - age / life + 0.25, 4.0);
		}
	}
	return vec4(c, 1.0);
}

// --- 3: resplandor que late, ondas con la forma de la caja y destellos ---
vec4 pulse(vec2 p, float d) {
	const float BEAT = 2.0;
	float beat = fract(t / BEAT);
	float swell = pow(1.0 - beat, 2.0);
	float start = ease_out(t / 0.25);
	float halo = steps(1.0 - d / (16.0 + 16.0 * swell), 6.0);
	vec3 c = accent.rgb * halo * (0.38 + 0.4 * swell) * start;
	// Ondas: contornos de la caja que se alejan y se apagan.
	for (int i = 0; i < 2; i++) {
		float age = t - float(i) * 0.22 - floor((t - float(i) * 0.22) / BEAT) * BEAT;
		if (t < float(i) * 0.22) continue;
		float k = age / 1.5;
		if (k > 1.0) continue;
		float radius = floor(2.0 + 76.0 * ease_out(k * 0.8));
		float width = k < 0.5 ? 2.0 : 1.0;
		if (d >= radius && d < radius + width) {
			c += mix(light.rgb, accent.rgb, min(k * 2.0, 1.0)) * steps(1.0 - k, 8.0) * (i == 0 ? 0.8 : 0.4);
		}
	}
	// Destellos de cuatro puntas alrededor.
	for (int i = 0; i < 12; i++) {
		float fi = float(i);
		float born = fi / 12.0 * BEAT * 2.0;
		float age = mod(t - born, BEAT * 2.0);
		if (age > 0.6 || age > t) continue;
		vec2 n;
		// Repartidos: cada uno salta casi media vuelta respecto al anterior.
		vec2 o = on_frame(perimeter() * fract(fi * 0.4166 + 0.06 * hash(fi)), n);
		vec2 at = floor(o + n * (10.0 + 30.0 * hash(fi + 20.0)));
		float k = age / 0.6;
		float arm = floor(sin(k * PI) * (i % 3 == 0 ? 9.9 : 6.9));
		vec2 r = abs(p - at);
		float cross_len = r.x + r.y;
		if (min(r.x, r.y) == 0.0 && cross_len <= arm) {
			c += mix(light.rgb, accent.rgb, cross_len / 9.0) * (1.0 - 0.6 * cross_len / max(arm, 1.0));
		} else if (max(r.x, r.y) <= 2.0 && cross_len <= 3.0 && arm >= 5.0) {
			c += accent.rgb * (cross_len < 3.0 ? 0.8 : 0.4);
		}
	}
	return vec4(c, 1.0);
}

void fragment() {
	vec2 p = floor(UV * rect_size);
	float d = ring(p);
	vec4 c = vec4(0.0);
	if (d >= 1.0) {
		if (mode == 1) c = rays(p, d);
		else if (mode == 2) c = runner(p, d);
		else if (mode == 3) c = pulse(p, d);
	}
	c.rgb = min(c.rgb, vec3(1.0));
	// Luz que tapa en parte lo de detrás: así no quema las rocas que quedan debajo.
	COLOR = vec4(c.rgb, max(c.r, max(c.g, c.b)) * 0.75);
}
