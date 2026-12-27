class_name Isola
extends Node3D
## Terreno dell'isola + decorazioni (modelli Kenney CC0 in
## assets/external/kenney-nature + ciuffi/fiori del codice).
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

const MODELLI := {
	"palma": "res://assets/external/kenney-nature/tree_palm.obj",
	"palma_curva": "res://assets/external/kenney-nature/tree_palmBend.obj",
	"palma_alta": "res://assets/external/kenney-nature/tree_palmTall.obj",
	"albero": "res://assets/external/kenney-nature/tree_default.obj",
	"albero2": "res://assets/external/kenney-nature/tree_oak.obj",
	"cespuglio": "res://assets/external/kenney-nature/plant_bushLarge.obj",
	"roccia": "res://assets/external/kenney-nature/rock_largeB.obj",
	"roccia_p": "res://assets/external/kenney-nature/rock_smallA.obj",
}

@export var seme := 7
@export var densita := 1.0

var _decor: Node3D
var _rng := RandomNumberGenerator.new()
var _mesh_cache := {}

var _mat_erba := _materiale(Color(0.32, 0.62, 0.26))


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


# --- Decorazioni ---

static func _materiale(colore: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = colore
	m.roughness = 0.9
	return m


var _mat_contorno_unico: ShaderMaterial


func _contorno(_larghezza: float) -> ShaderMaterial:
	# Un solo materiale per tutti gli alberi: larghezza fissa in spazio
	# modello (0.012 x scala istanza ~4 = contorno di ~5 cm nel mondo).
	if _mat_contorno_unico == null:
		_mat_contorno_unico = ShaderMaterial.new()
		_mat_contorno_unico.shader = load("res://shaders/contorno.gdshader")
		_mat_contorno_unico.set_shader_parameter("larghezza", 0.012)
	return _mat_contorno_unico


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


## Modello Kenney (OBJ, base a terra): scala in metri veri nel mondo.
## Tinte morbide per superficie (i colori del pacchetto sono troppo accesi):
## alberi = [tronco, foglie], cespuglio = [foglie], rocce = [grigio, chiaro, muschio].
func _modello(nome: String, pos: Vector3, scala: float) -> MeshInstance3D:
	if not _mesh_cache.has(nome):
		_mesh_cache[nome] = load(MODELLI[nome])
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh_cache[nome]
	var tinte: Array
	if nome.begins_with("roccia"):
		tinte = [Color(0.52, 0.50, 0.47), Color(0.64, 0.62, 0.58), Color(0.42, 0.56, 0.36)]
	elif nome == "cespuglio":
		tinte = [Color(0.34, 0.60, 0.32)]
	else:
		tinte = [Color(0.52, 0.36, 0.23), Color(0.38, 0.64, 0.34)]
	for i in mi.mesh.get_surface_count():
		var m := StandardMaterial3D.new()
		m.albedo_color = tinte[min(i, tinte.size() - 1)]
		m.roughness = 0.9
		mi.set_surface_override_material(i, m)
	mi.position = pos
	mi.scale = Vector3.ONE * scala
	mi.rotation.y = _rng.randf_range(0.0, TAU)
	if DisplayServer.get_name() != "headless":
		mi.material_overlay = _contorno(0.035 / scala)
	_decor.add_child(mi)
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

	var palme := ["palma_alta", "palma", "palma_curva"]
	for i in int(round(5.0 * d)):
		_modello(palme[i % palme.size()], _punto(2.0, 6.8), _rng.randf_range(3.4, 4.6))
	for i in int(round(4.0 * d)):
		var nome2 := "albero" if i % 2 == 0 else "albero2"
		_modello(nome2, _punto(1.5, 6.5), _rng.randf_range(3.0, 4.0))
	for i in int(round(6.0 * d)):
		_modello("cespuglio", _punto(3.0, 7.2), _rng.randf_range(2.2, 3.4))
	for i in int(round(5.0 * d)):
		var nome3 := "roccia" if i % 2 == 0 else "roccia_p"
		_modello(nome3, _punto(8.5, 12.5), _rng.randf_range(1.8, 2.8))

	# Ciuffi d'erba e fiorellini sul prato (forme arrotondate del codice).
	for i in int(round(20.0 * d)):
		var ciuffo := CylinderMesh.new()
		ciuffo.top_radius = 0.02
		ciuffo.bottom_radius = 0.22
		ciuffo.height = 0.5
		ciuffo.radial_segments = 6
		var pe := _punto(1.0, 7.4)
		_pezzo(ciuffo, _mat_erba, pe + Vector3(0, 0.22 * scale.y, 0), decor,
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
			pf + Vector3(0, 0.2 * scale.y, 0), decor)
