extends Node3D
## Barca a vela: si muove con WASD; il modello visibile e' il GLB di Sculta
## (assets/models/barca.glb, istanza in scenes/barca.tscn sotto ParteVisiva).
## Il nodo radice fa solo yaw+posizione; il dondolio sta in ParteVisiva,
## cosi' il movimento resta piatto sull'acqua (y della radice fissa).

const VEL_MAX := 10.5
const VEL_RETRO := -2.5
const ACCEL := 6.5
const ATTRITO := 2.0
const STERZO := deg_to_rad(50.0)

var velocita := 0.0
var attraccata := false
var _tempo := 0.0

@onready var visiva: Node3D = $ParteVisiva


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
		_dondolio(delta)
		return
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

	_dondolio(delta)


## Attracca al posto del molo (chiamato da scripts/main.gd col tasto E).
func attracca(posto: Vector3, yaw: float) -> void:
	attraccata = true
	velocita = 0.0
	global_position = Vector3(posto.x, 0.3, posto.z)
	rotation.y = yaw


## Molla gli ormeggi: si torna a navigare.
func salpa() -> void:
	attraccata = false


func _dondolio(delta: float) -> void:
	_tempo += delta
	visiva.position.y = sin(_tempo * 1.1) * 0.18
	visiva.rotation.z = sin(_tempo * 0.9) * 0.04
	visiva.rotation.x = sin(_tempo * 0.7 + 1.0) * 0.03
