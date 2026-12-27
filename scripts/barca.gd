extends Node3D
## Barca a vela: costruisce i pezzi visibili e si muove con WASD.
## Il nodo radice fa solo yaw+posizione; il dondolio sta in ParteVisiva,
## cosi' il movimento resta piatto sull'acqua (y della radice fissa).

const VEL_MAX := 10.5
const VEL_RETRO := -2.5
const ACCEL := 6.5
const ATTRITO := 2.0
const STERZO := deg_to_rad(50.0)

var velocita := 0.0
var _tempo := 0.0

@onready var visiva: Node3D = $ParteVisiva


func _ready() -> void:
	_costruisci()


func _physics_process(delta: float) -> void:
	var avanti := Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)
	var indietro := Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)
	var sinistra := Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
	var destra := Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
	muovi(delta, avanti, indietro, sinistra, destra)


## Un passo di movimento. Separato dai tasti cosi' i test headless lo chiamano
## direttamente (in headless non si possono "premere" tasti veri).
func muovi(delta: float, avanti: bool, indietro: bool, sinistra: bool, destra: bool) -> void:
	if avanti:
		velocita = move_toward(velocita, VEL_MAX, ACCEL * delta)
	elif indietro:
		velocita = move_toward(velocita, VEL_RETRO, ACCEL * delta)
	else:
		velocita = move_toward(velocita, 0.0, ATTRITO * delta)

	var sterzo := (1.0 if sinistra else 0.0) - (1.0 if destra else 0.0)
	# Si gira poco da fermo, bene in moto (timone + vela).
	var fattore := clampf(absf(velocita) / 3.0, 0.15, 1.0)
	rotate_y(sterzo * STERZO * fattore * delta)

	# Avanti nel senso della barca: (0,0,-1) ruotato dello yaw.
	var dir := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
	position += dir * velocita * delta

	# Le isole sono cerchi nel piano: la barca viene spinta fuori dal raggio
	# (niente fisica vera per ora, la barca e' un Node3D senza corpo).
	if is_inside_tree():
		for isola in get_tree().get_nodes_in_group("isole"):
			var centro := (isola as Node3D).global_position
			var raggio := float(isola.get_meta("raggio", 12.0)) + 2.0
			var d := Vector2(position.x - centro.x, position.z - centro.z)
			if d.length() < raggio:
				if d.length() < 0.001:
					d = Vector2.RIGHT
				var spinta := d.normalized() * raggio
				position.x = centro.x + spinta.x
				position.z = centro.z + spinta.y

	_tempo += delta
	visiva.position.y = sin(_tempo * 1.1) * 0.18
	visiva.rotation.z = sin(_tempo * 0.9) * 0.04
	visiva.rotation.x = sin(_tempo * 0.7 + 1.0) * 0.03


# --- Costruzione visiva (pezzi semplici, niente asset esterni) ---

func _materiale(colore: Color, cull_disattivato := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = colore
	m.roughness = 0.8
	if cull_disattivato:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _pezzo(mesh: Mesh, colore: Color, pos: Vector3, rot_deg := Vector3.ZERO,
		cull_disattivato := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _materiale(colore, cull_disattivato)
	mi.position = pos
	mi.rotation_degrees = rot_deg
	visiva.add_child(mi)
	return mi


func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(d)


func _costruisci() -> void:
	# Scafo: sezioni da prua (z=-3.2) a poppa (z=2.6).
	# Ogni sezione: [z, semilarghezza_sopra, semilarghezza_sotto, y_coperta, y_chiglia]
	var sezioni: Array = [
		[-3.2, 0.06, 0.02, 1.18, 0.62],
		[-1.7, 1.02, 0.52, 1.02, -0.32],
		[0.6, 1.22, 0.72, 1.00, -0.48],
		[2.6, 1.08, 0.62, 1.18, -0.24],
	]
	var punti: Array = []  # per sezione: [sotto_sx, sopra_sx, sopra_dx, sotto_dx]
	for s in sezioni:
		punti.append([
			Vector3(-s[2], s[4], s[0]),
			Vector3(-s[1], s[3], s[0]),
			Vector3(s[1], s[3], s[0]),
			Vector3(s[2], s[4], s[0]),
		])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in punti.size() - 1:
		var p: Array = punti[i]
		var q: Array = punti[i + 1]
		_quad(st, p[0], q[0], q[1], p[1])  # fianco sinistro
		_quad(st, p[2], q[2], q[3], p[3])  # fianco destro
		_quad(st, p[3], q[3], q[0], p[0])  # fondo
		_quad(st, p[1], q[1], q[2], p[2])  # coperta
	_quad(st, punti[0][0], punti[0][1], punti[0][2], punti[0][3])  # prua
	var p3: Array = punti[punti.size() - 1]
	_quad(st, p3[0], p3[3], p3[2], p3[1])  # poppa
	st.generate_normals()
	_pezzo(st.commit(), Color(0.48, 0.30, 0.16), Vector3.ZERO, Vector3.ZERO, true)

	# Cabina sulla coperta.
	var cabina := BoxMesh.new()
	cabina.size = Vector3(1.3, 0.7, 1.8)
	_pezzo(cabina, Color(0.76, 0.64, 0.45), Vector3(0, 1.35, 0.9))

	# Albero e boma.
	var albero := CylinderMesh.new()
	albero.top_radius = 0.06
	albero.bottom_radius = 0.09
	albero.height = 4.4
	_pezzo(albero, Color(0.30, 0.18, 0.09), Vector3(0, 3.2, -0.5))

	# Pennone (asta orizzontale in cima) e vela quadra pirata:
	# si vede bene anche dalla telecamera dietro la barca.
	var pennone := CylinderMesh.new()
	pennone.top_radius = 0.05
	pennone.bottom_radius = 0.05
	pennone.height = 3.1
	_pezzo(pennone, Color(0.30, 0.18, 0.09), Vector3(0, 4.82, -0.62), Vector3(0, 0, 90))

	var vela := SurfaceTool.new()
	vela.begin(Mesh.PRIMITIVE_TRIANGLES)
	_quad(vela,
		Vector3(-1.7, 2.1, -0.62), Vector3(1.7, 2.1, -0.62),
		Vector3(1.35, 4.75, -0.62), Vector3(-1.35, 4.75, -0.62))
	vela.generate_normals()
	_pezzo(vela.commit(), Color(0.88, 0.83, 0.70), Vector3.ZERO, Vector3.ZERO, true)

	# Timone a poppa.
	var timone := BoxMesh.new()
	timone.size = Vector3(0.12, 1.0, 0.5)
	_pezzo(timone, Color(0.30, 0.18, 0.09), Vector3(0, 0.45, 2.78))
