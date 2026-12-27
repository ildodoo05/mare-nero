class_name Isola
extends Node3D
## Terreno dell'isola + decorazioni procedurali (palme, alberi, rocce, cespugli).
## Le quote sono in coordinate locali della scena isola.tscn: istanziando la
## scena con scale diverse (vedi main) il terreno si ingrandisce, quota() resta
## valida perche' to_local() tiene gia' conto della scala del nodo.
## Le decorazioni stanno sotto "Decorazioni", contro-scalata in _ready()
## cosi' alberi e rocce restano della stessa misura anche sulle isole grandi.

const R_PRATO := 7.5
const R_FIANCO := 9.5
const R_RIVA := 13.2
const Y_PRATO := 1.85
const Y_FIANCO := 0.95

@export var seme := 7
@export var densita := 1.0


func _ready() -> void:
	var decor := Node3D.new()
	decor.name = "Decorazioni"
	add_child(decor)
	if scale.x != 0.0 and scale.y != 0.0 and scale.z != 0.0:
		decor.scale = Vector3(1.0 / scale.x, 1.0 / scale.y, 1.0 / scale.z)
	_costruisci_decorazioni(decor)


func quota(punto_mondo: Vector3) -> float:
	var loc := to_local(punto_mondo)
	return _quota_r(Vector2(loc.x, loc.z).length()) * scale.y


func _quota_r(r: float) -> float:
	if r > R_RIVA:
		return -999.0
	if r <= R_PRATO:
		return Y_PRATO
	if r <= R_FIANCO:
		return lerpf(Y_PRATO, Y_FIANCO, (r - R_PRATO) / (R_FIANCO - R_PRATO))
	var t := r / 14.0
	return -0.9 + 2.52 * sqrt(maxf(0.0, 1.0 - t * t))


# --- Decorazioni procedurali ---

var _decor: Node3D
var _rng := RandomNumberGenerator.new()

var _mat_tronco := _materiale(Color(0.42, 0.28, 0.15))
var _mat_foglia := _materiale(Color(0.18, 0.45, 0.20))
var _mat_foglia2 := _materiale(Color(0.25, 0.55, 0.24))
var _mat_roccia := _materiale(Color(0.48, 0.48, 0.50))
var _mat_cespuglio := _materiale(Color(0.16, 0.40, 0.18))
var _mat_erba := _materiale(Color(0.32, 0.62, 0.26))


static func _materiale(colore: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = colore
	m.roughness = 0.9
	return m


func _pezzo(mesh: Mesh, mat: Material, pos: Vector3, parent: Node3D,
		rot := Vector3.ZERO, scl := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	parent.add_child(mi)
	return mi


func _punto(r_min: float, r_max: float) -> Vector3:
	var angolo := _rng.randf_range(0.0, TAU)
	var r := _rng.randf_range(r_min, r_max)
	# Posizione in spazio "decor": va moltiplicata per la scala del nodo,
	# cosi' la contro-scala di Decorazioni la riporta giusta nel mondo
	# (alberi sparsi su tutta l'isola ingrandita, ma di misura normale).
	return Vector3(cos(angolo) * r * scale.x, _quota_r(r) * scale.y,
		sin(angolo) * r * scale.z)


func _costruisci_decorazioni(decor: Node3D) -> void:
	_decor = decor
	_rng.seed = seme
	var d := densita

	# Palme: tronco inclinato + 5 fronde piatte al vento.
	var n_palme := int(round(4.0 * d))
	for i in n_palme:
		_palme(_punto(2.0, 6.8), _rng.randf_range(0.85, 1.2))
	# Alberi tondi: tronco + due chiome.
	for i in int(round(3.0 * d)):
		_albero_tondo(_punto(1.5, 6.5))
	# Rocce sulla sabbia e sul prato.
	for i in int(round(5.0 * d)):
		var p := _punto(8.5, 12.5)
		var roccia := SphereMesh.new()
		roccia.radius = _rng.randf_range(0.7, 1.5)
		roccia.height = roccia.radius * 2.0
		roccia.radial_segments = 10
		roccia.rings = 6
		_pezzo(roccia, _mat_roccia, p + Vector3(0, roccia.radius * 0.25, 0), decor,
			Vector3(0, _rng.randf_range(0, TAU), 0),
			Vector3(1, _rng.randf_range(0.5, 0.8), 1))
	# Cespugli, ciuffi d'erba e fiorellini sul prato.
	for i in int(round(6.0 * d)):
		var cespo := SphereMesh.new()
		cespo.radius = _rng.randf_range(0.5, 0.9)
		cespo.height = cespo.radius * 2.0
		cespo.radial_segments = 12
		cespo.rings = 6
		var pc := _punto(3.0, 7.2)
		_pezzo(cespo, _mat_cespuglio, pc + Vector3(0, cespo.radius * 0.4, 0), decor,
			Vector3.ZERO, Vector3(1, 0.65, 1))
	for i in int(round(20.0 * d)):
		var ciuffo := CylinderMesh.new()
		ciuffo.top_radius = 0.02
		ciuffo.bottom_radius = 0.22
		ciuffo.height = 0.5
		ciuffo.radial_segments = 6
		var pe := _punto(1.0, 7.4)
		_pezzo(ciuffo, _mat_erba, pe + Vector3(0, 0.22, 0), decor,
			Vector3(_rng.randf_range(-0.15, 0.15), 0, _rng.randf_range(-0.15, 0.15)))
	for i in int(round(12.0 * d)):
		var fiore := SphereMesh.new()
		fiore.radius = 0.13
		fiore.height = 0.26
		fiore.radial_segments = 8
		fiore.rings = 4
		var colori := [Color(0.9, 0.3, 0.3), Color(0.95, 0.8, 0.25), Color(0.7, 0.4, 0.9)]
		var pf := _punto(1.5, 7.4)
		_pezzo(fiore, _materiale(colori[_rng.randi_range(0, 2)]),
			pf + Vector3(0, 0.2, 0), decor)


func _palme(base: Vector3, scala: float) -> void:
	var pivot := Node3D.new()
	pivot.position = base
	pivot.rotation.y = _rng.randf_range(0, TAU)
	pivot.rotation.z = _rng.randf_range(0.1, 0.28)
	pivot.scale = Vector3.ONE * scala
	_decor.add_child(pivot)
	var tronco := CylinderMesh.new()
	tronco.top_radius = 0.14
	tronco.bottom_radius = 0.24
	tronco.height = 3.8
	tronco.radial_segments = 8
	_pezzo(tronco, _mat_tronco, Vector3(0, 1.9, 0), pivot)
	var cima := Node3D.new()
	cima.position = Vector3(0, 3.8, 0)
	pivot.add_child(cima)
	for k in 5:
		var fronda_pivot := Node3D.new()
		fronda_pivot.rotation.y = TAU * float(k) / 5.0 + _rng.randf_range(-0.2, 0.2)
		cima.add_child(fronda_pivot)
		var fronda := BoxMesh.new()
		fronda.size = Vector3(2.3, 0.06, 0.55)
		_pezzo(fronda, _mat_foglia, Vector3(1.05, -0.18, 0), fronda_pivot,
			Vector3(0, 0, -0.28))


func _albero_tondo(base: Vector3) -> void:
	var tronco := CylinderMesh.new()
	tronco.top_radius = 0.16
	tronco.bottom_radius = 0.26
	tronco.height = 2.2
	tronco.radial_segments = 8
	_pezzo(tronco, _mat_tronco, base + Vector3(0, 1.1, 0), _decor)
	var chioma := SphereMesh.new()
	chioma.radius = 1.25
	chioma.height = 2.5
	chioma.radial_segments = 12
	chioma.rings = 8
	_pezzo(chioma, _mat_foglia2, base + Vector3(0, 2.9, 0), _decor)
	var chioma2 := SphereMesh.new()
	chioma2.radius = 0.85
	chioma2.height = 1.7
	chioma2.radial_segments = 12
	chioma2.rings = 8
	_pezzo(chioma2, _mat_foglia, base + Vector3(0.8, 2.3, 0.3), _decor)
