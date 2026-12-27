shader_type spatial;

// Onde: due sine (lunghezza ~18-23 m) + increspatura fine sulle normali.
// La barca campiona la stessa formula in scripts/barca.gd (_onda).
uniform float ampiezza = 0.24;
uniform vec4 colore_basso : source_color = vec4(0.015, 0.10, 0.22, 1.0);
uniform vec4 colore_alto : source_color = vec4(0.05, 0.33, 0.46, 1.0);
uniform vec4 colore_cielo : source_color = vec4(0.55, 0.75, 0.90, 1.0);
// Prototipo: schiuma sulla battigia dell'isola del porto (20,-40, riva ~13.5).
uniform vec2 centro_isola = vec2(20.0, -40.0);
uniform float raggio_riva = 13.5;

varying float altezza;
varying vec3 mondo;

void vertex() {
	float t = TIME;
	float a = VERTEX.x * 0.35 + t * 1.6;
	float b = VERTEX.z * 0.27 + t * 1.15;
	VERTEX.y += sin(a) * ampiezza + cos(b) * ampiezza;
	altezza = VERTEX.y;
	mondo = VERTEX;
	vec3 n = vec3(
		-ampiezza * 0.35 * cos(a),
		1.0,
		ampiezza * 0.27 * sin(b));
	// Increspatura fine: solo sulla normale, per i riflessi del sole.
	n.x += sin(VERTEX.x * 1.3 + VERTEX.z * 0.7 + t * 2.0) * 0.05;
	n.z += cos(VERTEX.x * 0.6 - VERTEX.z * 1.1 + t * 1.7) * 0.05;
	NORMAL = normalize(n);
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 vista = normalize(VIEW);
	float fresnel = pow(1.0 - max(dot(n, vista), 0.0), 3.0);
	vec3 col = mix(colore_basso.rgb, colore_alto.rgb, smoothstep(-0.35, 0.55, altezza));
	col = mix(col, colore_cielo.rgb, fresnel * 0.55);
	// Schiuma sulle creste, rotta dal moto.
	float schiuma = smoothstep(0.30, 0.48, altezza)
		* (0.55 + 0.45 * sin(mondo.x * 1.7 + mondo.z * 1.3 + TIME * 1.5));
	// Battigia: fascia di schiuma che respira sulla riva dell'isola del porto.
	float d_isola = distance(mondo.xz, centro_isola);
	float ang_isola = atan(mondo.z - centro_isola.y, mondo.x - centro_isola.x);
	float riva = raggio_riva + sin(ang_isola * 7.0) * 0.9 + sin(ang_isola * 13.0 + 1.7) * 0.5;
	float fascia = exp(-abs(d_isola - riva) * 0.55);
	float onde_riva = 0.5 + 0.5 * sin(d_isola * 2.2 - TIME * 2.2 + sin(ang_isola * 9.0) * 1.5);
	schiuma += fascia * onde_riva * 0.9;
	ALBEDO = mix(col, vec3(0.95), clamp(schiuma, 0.0, 0.85));
	ROUGHNESS = 0.28;
	SPECULAR = 0.65;
}
