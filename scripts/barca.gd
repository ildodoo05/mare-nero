extends Node3D
## Barca a vela: si muove con WASD; il modello visibile e' il GLB di Sculta
## (assets/models/barca.glb, istanza in scenes/barca.tscn sotto ParteVisiva).
## Il nodo radice fa solo yaw+posizione; beccheggio/rollio/heave stanno in
## ParteVisiva e campionano le stesse onde dello shader del mare (_onda).
## Il nodo Scuia (piano trasparente dietro la poppa) e' la scia di schiuma.

const VEL_MAX := 10.5
const VEL_RETRO := -2.5
const ACCEL := 5.0
const ATTRITO := 2.0
const STERZO := deg_to_rad(50.0)

var velocita := 0.0
var attraccata := false
var _tempo := 0.0
var _sterzo := 0.0

@onready var visiva: Node3D = $ParteVisiva
@onready var scia: MeshInstance3D = $Scuia


func _ready() -> void:
	_ritocchi_cartoon()


## Palette morbida + contorno leggero su tutte le parti del GLB.
func _ritocchi_cartoon() -> void:
	var contorno := ShaderMaterial.new()
	contorno.shader = load("res://shaders/contorno.gdshader")
	contorno.set_shader_parameter("larghezza", 0.025)
	var parti: Array = []
	_trova_mesh(visiva, parti)
	for mi in parti:
		if DisplayServer.get_name() != "headless":
			(mi as MeshInstance3D).material_overlay = contorno
	_imposta_colore("scafo", Color(0.45, 0.29, 0.17))
	_imposta_colore("coperta", Color(0.70, 0.54, 0.34))
	_imposta_colore("cabina", Color(0.82, 0.70, 0.52))
	_imposta_colore("vela", Color(0.96, 0.91, 0.80))


func _trova_mesh(n: Node, out: Array) -> void:
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		_trova_mesh(c, out)


func _imposta_colore(nome: String, colore: Color) -> void:
	var nodo := visiva.find_child(nome, true, false) as MeshInstance3D
	if nodo != null:
		var m := StandardMaterial3D.new()
		m.albedo_color = colore
		m.roughness = 0.65
		nodo.material_override = m


func _physics_process(delta: float) -> void:
	var avanti := Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)
	var indietro := Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)
	var sinistra := Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
	var destra := Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
	muovi(delta, avanti, indietro, sinistra, destra)


## Un passo di movimento. Separato dai tasti cosi' i test headless lo chiamano
## direttamente (in headless non si possono "premere" tasti veri).
func muovi(delta: float, avanti: bool, indietro: bool, sinistra: bool, destra: bool) -> void:
	if attraccata:
		velocita = 0.0
		_sterzo = 0.0
		_dondolio(delta)
		_aggiorna_scia()
		return
	if avanti:
		velocita = move_toward(velocita, VEL_MAX, ACCEL * delta)
	elif indietro:
		velocita = move_toward(velocita, VEL_RETRO, ACCEL * delta)
	else:
		velocita = move_toward(velocita, 0.0, ATTRITO * delta)

	# Sterzo ammorbidito: il timone non scatta da un lato all'altro.
	var sterzo_base := (1.0 if sinistra else 0.0) - (1.0 if destra else 0.0)
	_sterzo = lerpf(_sterzo, sterzo_base, 1.0 - exp(-8.0 * delta))
	# Si gira poco da fermo, bene in moto (timone + vela).
	var fattore := clampf(absf(velocita) / 3.0, 0.15, 1.0)
	rotate_y(_sterzo * STERZO * fattore * delta)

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

	_dondolio(delta)
	_aggiorna_scia()


## Attracca al posto del molo (chiamato da scripts/main.gd col tasto E).
func attracca(posto: Vector3, yaw: float) -> void:
	attraccata = true
	velocita = 0.0
	global_position = Vector3(posto.x, 0.3, posto.z)
	rotation.y = yaw


## Molla gli ormeggi: si torna a navigare.
func salpa() -> void:
	attraccata = false


## Altezza dell'onda del mare in un punto del mondo: stessa formula
## dello shader (shaders/mare.gdshader), ampiezza 0.24, frequenze 0.35/0.27.
func _onda(x: float, z: float) -> float:
	return sin(x * 0.35 + _tempo * 1.6) * 0.24 + cos(z * 0.27 + _tempo * 1.15) * 0.24


func _dondolio(delta: float) -> void:
	_tempo += delta
	# Campiona l'onda a prua/popa e ai fianchi, come farebbe lo scafo vero.
	var avanti := Vector3(-sin(rotation.y), 0, -cos(rotation.y))
	var lato := Vector3(cos(rotation.y), 0, -sin(rotation.y))
	var p := global_position
	var h_prua := _onda(p.x + avanti.x * 2.2, p.z + avanti.z * 2.2)
	var h_poppa := _onda(p.x - avanti.x * 2.2, p.z - avanti.z * 2.2)
	var h_destra := _onda(p.x + lato.x * 1.2, p.z + lato.z * 1.2)
	var h_sinistra := _onda(p.x - lato.x * 1.2, p.z - lato.z * 1.2)
	var h_media := (h_prua + h_poppa + h_destra + h_sinistra) * 0.25
	visiva.position.y = h_media * 0.75
	visiva.rotation.x = atan2(h_prua - h_poppa, 4.4) * 0.8
	# Rollio d'onda + sbandamento quando si gira (vela che tira).
	var fattore := clampf(absf(velocita) / 3.0, 0.0, 1.0)
	var sbandamento := -_sterzo * fattore * 0.10
	visiva.rotation.z = atan2(h_destra - h_sinistra, 2.4) * 0.8 + sbandamento


func _aggiorna_scia() -> void:
	var f := clampf(absf(velocita) / VEL_MAX, 0.0, 1.0)
	scia.visible = f > 0.25
	scia.scale = Vector3(0.6 + f * 0.7, 1, 0.3 + f)
	# Il bordo anteriore resta attaccato alla poppa (z=+3 in locale).
	scia.position.z = 2.8 + 3.5 * scia.scale.z
