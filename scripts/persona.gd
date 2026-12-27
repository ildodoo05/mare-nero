class_name Persona
extends Node3D
## Il pirata a piedi: attivo solo dopo l'attracco (vedi scripts/main.gd).
## WASD muove rispetto alla telecamera; l'altezza segue molo/isola.

const VELOCITA := 4.3
const R_CAMMINABILE := 15.5

var attivo := false
var _cammino := 0.0
var _ampiezza := 0.0

var _gamba_sx: Node3D
var _gamba_dx: Node3D
var _braccio_sx: Node3D
var _braccio_dx: Node3D

@onready var corpo: Node3D = $Corpo


func _ready() -> void:
	_costruisci()


func _physics_process(delta: float) -> void:
	if not attivo:
		return
	var cam := get_node_or_null("../Telecamera") as Camera3D
	if cam == null:
		return
	var x := (1.0 if Input.is_physical_key_pressed(KEY_D) else 0.0) \
		- (1.0 if Input.is_physical_key_pressed(KEY_A) else 0.0)
	var z := (1.0 if Input.is_physical_key_pressed(KEY_W) else 0.0) \
		- (1.0 if Input.is_physical_key_pressed(KEY_S) else 0.0)
	var avanti := -cam.global_transform.basis.z
	avanti.y = 0.0
	avanti = avanti.normalized()
	var destra := cam.global_transform.basis.x
	destra.y = 0.0
	destra = destra.normalized()
	passo(delta, destra * x + avanti * z)


## Un passo di cammino in una direzione del mondo. Separato dai tasti
## cosi' i test headless lo chiamano direttamente.
func passo(delta: float, direzione: Vector3) -> void:
	var dir := direzione
	dir.y = 0.0
	var in_moto := dir.length() > 0.01
	if in_moto:
		dir = dir.normalized()
		position += dir * VELOCITA * delta
		# Guarda dove cammina (il modello guarda verso -Z a yaw 0).
		var yaw_meta := atan2(-dir.x, -dir.z)
		rotation.y = lerp_angle(rotation.y, yaw_meta, 1.0 - exp(-10.0 * delta))
		_cammino += delta * VELOCITA * 2.2

		# Mai piu' lontano di cosi' dalla terra (niente passeggiate sul mare),
		# tranne quando si e' sopra il molo.
		if not _su_molo():
			for isola in get_tree().get_nodes_in_group("isole"):
				var centro := (isola as Node3D).global_position
				var d := Vector2(position.x - centro.x, position.z - centro.z)
				if d.length() > R_CAMMINABILE:
					var spinta := d.normalized() * R_CAMMINABILE
					position.x = centro.x + spinta.x
					position.z = centro.z + spinta.y
				break

	# Le casse sono cerchi nel piano: il pirata ci gira intorno.
	for ostacolo in get_tree().get_nodes_in_group("ostacoli"):
		var centro_o := (ostacolo as Node3D).global_position
		var raggio_o := float(ostacolo.get_meta("raggio", 0.85)) + 0.35
		var do := Vector2(position.x - centro_o.x, position.z - centro_o.z)
		if do.length() < raggio_o:
			if do.length() < 0.001:
				do = Vector2.RIGHT
			var spinta_o := do.normalized() * raggio_o
			position.x = centro_o.x + spinta_o.x
			position.z = centro_o.z + spinta_o.y

	# Altezza: pavimento del molo, terreno dell'isola o acqua bassa.
	var quota := _quota()
	position.y = lerpf(position.y, quota, 1.0 - exp(-12.0 * delta))

	# Animazione del cammino: gambe/braccia alternate, corpo su e giu'.
	_ampiezza = move_toward(_ampiezza, 1.0 if in_moto else 0.0, 6.0 * delta)
	var s := sin(_cammino) * _ampiezza
	_gamba_sx.rotation.x = s * 0.55
	_gamba_dx.rotation.x = -s * 0.55
	_braccio_sx.rotation.x = -s * 0.4
	_braccio_dx.rotation.x = s * 0.4
	corpo.position.y = absf(sin(_cammino)) * 0.05 * _ampiezza


func _su_molo() -> bool:
	for molo in get_tree().get_nodes_in_group("moli"):
		var loc := (molo as Node3D).to_local(global_position)
		if absf(loc.x) <= 5.0 and absf(loc.z) <= 1.5:
			return true
	return false


func _quota() -> float:
	for molo in get_tree().get_nodes_in_group("moli"):
		var loc := (molo as Node3D).to_local(global_position)
		if absf(loc.x) <= 5.0 and absf(loc.z) <= 1.5:
			return molo.global_position.y + float(molo.get_meta("altezza_deck", 1.61))
	for isola in get_tree().get_nodes_in_group("isole"):
		var q := (isola as Isola).quota(global_position)
		if q > -900.0:
			return q
	return -0.3  # acqua bassa vicino alla riva


# --- Costruzione visiva (pezzi semplici, niente asset esterni) ---

func _parte(mesh: Mesh, colore: Color, pos: Vector3, parent: Node3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var m := StandardMaterial3D.new()
	m.albedo_color = colore
	m.roughness = 0.85
	mi.material_override = m
	mi.position = pos
	parent.add_child(mi)
	return mi


func _arto(pos: Vector3, colore: Color) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pos
	corpo.add_child(pivot)
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.22, 0.85, 0.24)
	_parte(mesh, colore, Vector3(0, -0.42, 0), pivot)
	return pivot


func _costruisci() -> void:
	var pelle := Color(0.85, 0.62, 0.45)
	var giacca := Color(0.55, 0.20, 0.15)
	var pantaloni := Color(0.20, 0.22, 0.38)
	var nero := Color(0.10, 0.10, 0.12)

	_gamba_sx = _arto(Vector3(-0.14, 0.9, 0), pantaloni)
	_gamba_dx = _arto(Vector3(0.14, 0.9, 0), pantaloni)
	_braccio_sx = _arto(Vector3(-0.42, 1.42, 0), giacca)
	_braccio_sx.scale = Vector3(0.75, 0.85, 0.8)
	_braccio_dx = _arto(Vector3(0.42, 1.42, 0), giacca)
	_braccio_dx.scale = Vector3(0.75, 0.85, 0.8)

	var torso := CapsuleMesh.new()
	torso.radius = 0.30
	torso.height = 1.05
	_parte(torso, giacca, Vector3(0, 1.25, 0), corpo)

	var testa := SphereMesh.new()
	testa.radius = 0.27
	testa.height = 0.54
	_parte(testa, pelle, Vector3(0, 1.98, 0), corpo)

	var naso := BoxMesh.new()
	naso.size = Vector3(0.1, 0.1, 0.1)
	_parte(naso, pelle, Vector3(0, 1.95, -0.27), corpo)

	var falda := CylinderMesh.new()
	falda.top_radius = 0.42
	falda.bottom_radius = 0.42
	falda.height = 0.05
	_parte(falda, nero, Vector3(0, 2.18, 0), corpo)

	var cappello := CylinderMesh.new()
	cappello.top_radius = 0.26
	cappello.bottom_radius = 0.30
	cappello.height = 0.30
	_parte(cappello, nero, Vector3(0, 2.33, 0), corpo)
