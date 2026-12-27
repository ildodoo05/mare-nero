extends Node3D
## Ciclo del giorno (prototipo stile cartone): sole, cielo procedurale e
## nuvole cambiano con la fase. Tasto T = fase successiva (mattina ->
## mezzogiorno -> tramonto -> notte). La fase avanza anche da sola,
## piano piano, in [durata] secondi per giro completo.

@export var fase := 0.42
@export var durata := 300.0

var _sole: DirectionalLight3D
var _ambiente: WorldEnvironment
var _cielo: ProceduralSkyMaterial
var _env: Environment
var _nuvole: Array = []
var _mat_nuvole: StandardMaterial3D
var _t_premuto := false

# Fasi: [fase, elevazione sole, azimut, colore sole, energia, cielo su,
# cielo orizzonte, energia ambiente]
const FASI := [
	[0.00, 14.0, -55.0, Color(1.0, 0.82, 0.62), 1.05, Color(0.28, 0.48, 0.78),
		Color(0.96, 0.78, 0.58), 0.70],
	[0.25, 60.0, -25.0, Color(1.0, 0.97, 0.90), 1.30, Color(0.16, 0.38, 0.72),
		Color(0.66, 0.83, 0.92), 0.80],
	[0.50, 7.0, -85.0, Color(1.0, 0.56, 0.30), 1.30, Color(0.22, 0.32, 0.62),
		Color(1.0, 0.62, 0.36), 0.75],
	[0.75, 35.0, 140.0, Color(0.62, 0.76, 1.0), 0.40, Color(0.02, 0.04, 0.13),
		Color(0.09, 0.13, 0.27), 0.35],
]


func _ready() -> void:
	_sole = get_node_or_null("../Sole") as DirectionalLight3D
	_ambiente = get_node_or_null("../Ambiente") as WorldEnvironment
	if _ambiente != null and _ambiente.environment != null:
		_env = _ambiente.environment
		_cielo = _env.sky.sky_material as ProceduralSkyMaterial
	_crea_nuvole()
	aggiorna(0.0)


func _process(delta: float) -> void:
	fase = fmod(fase + delta / durata, 1.0)
	var t := Input.is_physical_key_pressed(KEY_T)
	if t and not _t_premuto:
		imposta_fase(_prossima_fase())
	_t_premuto = t
	aggiorna(delta)


func imposta_fase(f: float) -> void:
	fase = fmod(f + 1.0, 1.0)
	aggiorna(0.0)


func _prossima_fase() -> float:
	for s in FASI:
		if fase < float(s[0]) - 0.01:
			return float(s[0])
	return 0.0


func aggiorna(delta: float) -> void:
	var a: Array = FASI[0]
	var b: Array = FASI[0]
	var t := 0.0
	for i in FASI.size():
		var corrente: Array = FASI[i]
		var successivo: Array = FASI[(i + 1) % FASI.size()]
		var da := float(corrente[0])
		var a2 := float(successivo[0])
		if a2 <= da:
			a2 += 1.0
		var f := fase
		if f < da:
			f += 1.0
		if f >= da and f <= a2:
			a = corrente
			b = successivo
			t = (f - da) / (a2 - da)
			break
	var elev := lerpf(float(a[1]), float(b[1]), t)
	var azim := lerpf(float(a[2]), float(b[2]), t)
	var col_sole: Color = (a[3] as Color).lerp(b[3], t)
	var energia := lerpf(float(a[4]), float(b[4]), t)
	var su: Color = (a[5] as Color).lerp(b[5], t)
	var orizzonte: Color = (a[6] as Color).lerp(b[6], t)
	var amb := lerpf(float(a[7]), float(b[7]), t)

	if _sole != null:
		_sole.rotation_degrees = Vector3(-elev, azim, 0)
		_sole.light_color = col_sole
		_sole.light_energy = energia
	if _cielo != null:
		_cielo.sky_top_color = su
		_cielo.sky_horizon_color = orizzonte
		_cielo.ground_horizon_color = orizzonte.darkened(0.25)
		_cielo.ground_bottom_color = orizzonte.darkened(0.65)
	if _env != null:
		_env.ambient_light_energy = amb

	# Le nuvole scivolano piano e cambiano tinta col sole.
	if _mat_nuvole != null:
		var giorno := clampf((elev - 2.0) / 18.0, 0.0, 1.0)
		var tramonto := clampf(1.0 - absf(elev - 8.0) / 10.0, 0.0, 1.0) \
			* clampf(energia / 1.3, 0.0, 1.0)
		var col := Color(0.16, 0.20, 0.32).lerp(Color(0.98, 0.98, 1.0), giorno)
		col = col.lerp(Color(1.0, 0.72, 0.60), tramonto * 0.65)
		_mat_nuvole.albedo_color = Color(col.r, col.g, col.b, 0.85)
	for nuvola in _nuvole:
		(nuvola as Node3D).position.x += delta * 1.1
		if (nuvola as Node3D).position.x > 260.0:
			(nuvola as Node3D).position.x = -260.0


func _crea_nuvole() -> void:
	_mat_nuvole = StandardMaterial3D.new()
	_mat_nuvole.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_nuvole.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_nuvole.albedo_color = Color(1, 1, 1, 0.85)
	var sfera := SphereMesh.new()
	sfera.radius = 1.0
	sfera.height = 2.0
	sfera.radial_segments = 16
	sfera.rings = 8
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	for i in 12:
		var nuvola := Node3D.new()
		# Banda davanti alla partenza (z negativa): niente nuvole dietro
		# la telecamera iniziale, il mondo si esplora verso nord.
		nuvola.position = Vector3(rng.randf_range(-230.0, 230.0),
			rng.randf_range(52.0, 85.0), rng.randf_range(-230.0, -40.0))
		add_child(nuvola)
		_nuvole.append(nuvola)
		var n_soffici := rng.randi_range(5, 7)
		for k in n_soffici:
			var mi := MeshInstance3D.new()
			mi.mesh = sfera
			mi.material_override = _mat_nuvole
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var s := rng.randf_range(4.0, 7.0)
			mi.scale = Vector3(s * 1.5, s * 0.75, s)
			mi.position = Vector3(rng.randf_range(-2.2, 2.2),
				rng.randf_range(-0.7, 1.0), rng.randf_range(-1.2, 1.2))
			nuvola.add_child(mi)
