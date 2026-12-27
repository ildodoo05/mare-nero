shader_type spatial;

// Contorno leggero stile cartone: guscio espanso lungo le normali,
// facce posteriori, tinta scura morbida. Si usa come material_overlay.
render_mode cull_front, unshaded;

uniform float larghezza = 0.03;
uniform vec4 colore : source_color = vec4(0.16, 0.11, 0.09, 1.0);

void vertex() {
	VERTEX += NORMAL * larghezza;
}

void fragment() {
	ALBEDO = colore.rgb;
}
