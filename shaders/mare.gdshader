shader_type spatial;

// Onde semplici: due sine che salgono lungo X e Z. La stessa idea,
// in forma approssimata, muove la barca (scripts/barca.gd).
uniform float ampiezza = 0.24;
uniform vec4 colore_basso : source_color = vec4(0.015, 0.10, 0.22, 1.0);
uniform vec4 colore_alto : source_color = vec4(0.05, 0.33, 0.46, 1.0);

varying float altezza;

void vertex() {
	float t = TIME;
	float a = VERTEX.x * 0.35 + t * 1.6;
	float b = VERTEX.z * 0.27 + t * 1.15;
	VERTEX.y += sin(a) * ampiezza + cos(b) * ampiezza;
	altezza = VERTEX.y;
	// Normale approssimata dalle derivate delle due onde.
	NORMAL = normalize(vec3(
		-ampiezza * 0.35 * cos(a),
		1.0,
		ampiezza * 0.27 * sin(b)));
}

void fragment() {
	ALBEDO = mix(colore_basso.rgb, colore_alto.rgb, smoothstep(-0.35, 0.55, altezza));
	ROUGHNESS = 0.55;
	SPECULAR = 0.3;
}
