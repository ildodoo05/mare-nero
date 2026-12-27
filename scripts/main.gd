extends Node3D
## Coordinatore: tasto E attracca la barca al molo e fa scendere il pirata;
## E vicino alla barca lo fa risalire. La telecamera segue chi e' attivo.

const DIST_ATTRAcco := 6.0
const DIST_SALITA := 4.0

var _e_premuto := false

@onready var barca: Node3D = $Barca
@onready var persona: Node3D = $Persona
@onready var telecamera: Camera3D = $Telecamera
@onready var molo: Node3D = $Molo


func _process(_delta: float) -> void:
	var e := Input.is_physical_key_pressed(KEY_E)
	if e and not _e_premuto:
		_premi_e()
	_e_premuto = e


func _premi_e() -> void:
	if bool(barca.get("attraccata")):
		if bool(persona.get("attivo")) \
				and _distanza_xz(persona.global_position, barca.global_position) < DIST_SALITA:
			_sali()
		return

	# Posto barca accanto al molo: fine-est verso il mare, lato nord-ovest.
	var posto := molo.global_position \
		+ molo.global_transform.basis * Vector3(3.2, 0, 3.1)
	if _distanza_xz(barca.global_position, posto) < DIST_ATTRAcco:
		_scendi(posto)
		return

	# Spiaggia: vicino alla riva di un'isola (coordinate locali 13-17,
	# appena fuori dal cerchio di collisione della barca) ci si arena
	# e si sbarca sulla sabbia. Vale per tutte le isole, non solo il porto.
	for isola in get_tree().get_nodes_in_group("isole"):
		var loc := (isola as Node3D).to_local(barca.global_position)
		var r_loc := Vector2(loc.x, loc.z)
		if r_loc.length() >= 13.0 and r_loc.length() <= 17.0:
			_spiaggia(isola as Node3D, r_loc.normalized())
			return


func _spiaggia(isola: Node3D, dir_loc: Vector2) -> void:
	var fuori := barca.global_position - isola.global_position
	fuori.y = 0.0
	fuori = fuori.normalized()
	# Prua verso l'isola: forward(-sin,yaw,-cos) = -fuori.
	var yaw := atan2(fuori.x, fuori.z)
	var posto := isola.to_global(Vector3(dir_loc.x * 13.8, 0, dir_loc.y * 13.8))
	barca.call("attracca", posto, yaw)

	var arrivo := isola.to_global(Vector3(dir_loc.x * 12.4, 0, dir_loc.y * 12.4))
	persona.global_position = Vector3(arrivo.x,
		float(isola.call("quota", arrivo)), arrivo.z)
	persona.rotation.y = yaw
	persona.set("attivo", true)
	persona.visible = true
	telecamera.call("imposta_bersaglio", persona)


func _scendi(posto: Vector3) -> void:
	# La barca si allinea al molo, prua verso il mare aperto.
	var verso_mare := molo.global_transform.basis * Vector3.RIGHT
	verso_mare.y = 0.0
	verso_mare = verso_mare.normalized()
	var yaw_barca := atan2(-verso_mare.x, -verso_mare.z)
	barca.call("attracca", posto, yaw_barca)

	persona.global_position = molo.to_global(Vector3(3.8, 1.61, 0))
	persona.rotation.y = yaw_barca + PI  # guarda verso l'isola
	persona.set("attivo", true)
	persona.visible = true
	telecamera.call("imposta_bersaglio", persona)


func _sali() -> void:
	persona.set("attivo", false)
	persona.visible = false
	barca.call("salpa")
	telecamera.call("imposta_bersaglio", barca)


func _distanza_xz(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
