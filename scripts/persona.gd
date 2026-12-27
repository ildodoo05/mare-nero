class_name Persona
extends Node3D
## Il pirata a piedi: attivo solo dopo l'attracco (vedi scripts/main.gd).
## WASD muove rispetto alla telecamera, SHIFT corre, SPAZIO salta.
## L'altezza segue molo/isola; il moto e' ammorbidito (accelerazione).

const VELOCITA := 4.3
const CORSA := 7.0
const R_CAMMINABILE := 15.5

var attivo := false
var _cammino := 0.0
var _ampiezza := 0.0
var _vel := Vector3.ZERO
var _vy := 0.0
var _in_aria := false
var _tempo_anim := 0.0
var _mat_contorno: ShaderMaterial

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
	var velocita := CORSA if Input.is_physical_key_pressed(KEY_SHIFT) else VELOCITA
	var salto := Input.is_physical_key_pressed(KEY_SPACE)
	passo(delta, destra * x + avanti * z, velocita, salto)


## Un passo di cammino in una direzione del mondo, a una velocita' data.
## Separato dai tasti cosi' i test headless lo chiamano direttamente.
func passo(delta: float, direzione: Vector3, velocita_desiderata := VELOCITA,
		salto := false) -> void:
	var dir := direzione
	dir.y = 0.0
	var meta := Vector3.ZERO
	if dir.length() > 0.01:
		meta = dir.normalized() * velocita_desiderata
	# Accelerazione dolce: si parte e ci si ferma senza scatti.
	_vel = _vel.lerp(meta, 1.0 - exp(-8.0 * delta))
	_vel.y = 0.0
	position += _vel * delta

	var in_moto := _vel.length() > 0.4
	if in_moto:
		# Guarda dove cammina (il modello guarda verso -Z a yaw 0).
		var yaw_meta := atan2(-_vel.x, -_vel.z)
		rotation.y = lerp_angle(rotation.y, yaw_meta, 1.0 - exp(-10.0 * delta))
		_cammino += delta * _vel.length() * 2.2

		# Mai piu' lontano di cosi' dall'isola piu' vicina (niente passeggiate
		# sul mare), tranne quando si e' sopra il molo.
		if not _su_molo():
			_serra_all_isola_vicina()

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
	# In aria (salto) vince la gravita', a terra si segue il suolo.
	var quota := _quota()
	if _in_aria:
		_vy -= 14.0 * delta
		position.y += _vy * delta
		if position.y <= quota:
			position.y = quota
			_vy = 0.0
			_in_aria = false
	elif salto:
		_vy = 5.2
		_in_aria = true
		position.y += _vy * delta
	else:
		position.y = lerpf(position.y, quota, 1.0 - exp(-12.0 * delta))

	# Animazione: cammino/corsa alternati, posa di salto in aria,
	# sporgenza in avanti correndo, respiro da fermo.
	_tempo_anim += delta
	_ampiezza = move_toward(_ampiezza, 1.0 if in_moto else 0.0, 6.0 * delta)
	if _in_aria:
		_gamba_sx.rotation.x = 0.8
		_gamba_dx.rotation.x = -0.5
		_braccio_sx.rotation.x = 2.4
		_braccio_dx.rotation.x = 2.2
	else:
		var s := sin(_cammino) * _ampiezza
		_gamba_sx.rotation.x = s * 0.55
		_gamba_dx.rotation.x = -s * 0.55
		_braccio_sx.rotation.x = -s * 0.45
		_braccio_dx.rotation.x = s * 0.45
	var corsa := clampf(_vel.length() / CORSA, 0.0, 1.0)
	corpo.rotation.x = -corsa * 0.16
	var respiro := 1.0 + sin(_tempo_anim * 2.0) * 0.015 * (1.0 - _ampiezza)
	corpo.scale = Vector3(1, respiro, 1)
	corpo.position.y = absf(sin(_cammino)) * 0.05 * _ampiezza


func _serra_all_isola_vicina() -> void:
	var migliore: Node3D = null
	var migliore_loc := Vector3.ZERO
	var migliore_dist := INF
	for isola in get_tree().get_nodes_in_group("isole"):
		var loc := (isola as Node3D).to_local(global_position)
		var dist := Vector2(loc.x, loc.z).length()
		if dist < migliore_dist:
			migliore_dist = dist
			migliore = isola as Node3D
			migliore_loc = loc
	if migliore != null and migliore_dist > R_CAMMINABILE:
		var loc2 := migliore_loc
		loc2.x = Vector2(loc2.x, loc2.z).normalized().x * R_CAMMINABILE
		loc2.z = Vector2(migliore_loc.x, migliore_loc.z).normalized().y * R_CAMMINABILE
		var mondo := migliore.to_global(loc2)
		position.x = mondo.x
		position.z = mondo.z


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
	var quota_migliore := -999.0
	for isola in get_tree().get_nodes_in_group("isole"):
		var q := (isola as Isola).quota(global_position)
		if q > quota_migliore:
			quota_migliore = q
	if quota_migliore > -900.0:
		return quota_migliore
	return -0.3  # acqua bassa vicino alla riva


# --- Costruzione visiva (pezzi semplici, niente asset esterni) ---

func _parte(mesh: Mesh, colore: Color, pos: Vector3, parent: Node3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var m := StandardMaterial3D.new()
	m.albedo_color = colore
	m.roughness = 0.85
	mi.material_override = m
	if _mat_contorno == null:
		_mat_contorno = ShaderMaterial.new()
		_mat_contorno.shader = load("res://shaders/contorno.gdshader")
		_mat_contorno.set_shader_parameter("larghezza", 0.02)
	if DisplayServer.get_name() != "headless":
		mi.material_overlay = _mat_contorno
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
	var cuoio := Color(0.45, 0.30, 0.16)

	_gamba_sx = _arto(Vector3(-0.14, 0.9, 0), pantaloni)
	_gamba_dx = _arto(Vector3(0.14, 0.9, 0), pantaloni)
	for gamba in [_gamba_sx, _gamba_dx]:
		var stivale := BoxMesh.new()
		stivale.size = Vector3(0.24, 0.14, 0.36)
		_parte(stivale, nero, Vector3(0, -0.82, -0.05), gamba)

	_braccio_sx = _arto(Vector3(-0.42, 1.42, 0), giacca)
	_braccio_sx.scale = Vector3(0.75, 0.85, 0.8)
	_braccio_dx = _arto(Vector3(0.42, 1.42, 0), giacca)
	_braccio_dx.scale = Vector3(0.75, 0.85, 0.8)
	for braccio in [_braccio_sx, _braccio_dx]:
		var mano := SphereMesh.new()
		mano.radius = 0.11
		mano.height = 0.22
		_parte(mano, pelle, Vector3(0, -0.8, 0), braccio)

	var torso := CapsuleMesh.new()
	torso.radius = 0.30
	torso.height = 1.05
	_parte(torso, giacca, Vector3(0, 1.25, 0), corpo)

	var cintura := CylinderMesh.new()
	cintura.top_radius = 0.33
	cintura.bottom_radius = 0.33
	cintura.height = 0.14
	cintura.radial_segments = 16
	_parte(cintura, nero, Vector3(0, 1.02, 0), corpo)

	var zaino := BoxMesh.new()
	zaino.size = Vector3(0.38, 0.48, 0.20)
	_parte(zaino, cuoio, Vector3(0, 1.32, 0.34), corpo)

	var testa := SphereMesh.new()
	testa.radius = 0.27
	testa.height = 0.54
	_parte(testa, pelle, Vector3(0, 1.98, 0), corpo)

	var naso := BoxMesh.new()
	naso.size = Vector3(0.1, 0.1, 0.1)
	_parte(naso, pelle, Vector3(0, 1.95, -0.27), corpo)

	var sciarpa := TorusMesh.new()
	sciarpa.inner_radius = 0.17
	sciarpa.outer_radius = 0.30
	_parte(sciarpa, Color(0.75, 0.25, 0.20), Vector3(0, 1.72, 0), corpo)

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

	var fascia := CylinderMesh.new()
	fascia.top_radius = 0.305
	fascia.bottom_radius = 0.315
	fascia.height = 0.09
	fascia.radial_segments = 16
	_parte(fascia, Color(0.75, 0.25, 0.20), Vector3(0, 2.24, 0), corpo)
