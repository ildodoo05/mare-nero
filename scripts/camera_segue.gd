extends Camera3D
## Telecamera che segue la barca da dietro e dall'alto.
## Smorzamento esponenziale (1 - exp(-rate*dt)): stessa fluidita' a
## qualunque framerate, niente lerp fisso per frame.

@export var bersaglio_path: NodePath = NodePath("../Barca")
@export var distanza := 8.5
@export var altezza := 3.4
@export var velocita := 4.0

var bersaglio: Node3D


func _ready() -> void:
	bersaglio = get_node_or_null(bersaglio_path) as Node3D
	_aggiorna(0.0, true)  # aggancio immediato: niente "volo" al primo frame


func _process(delta: float) -> void:
	_aggiorna(delta, false)


## Cambia bersaglio con aggancio immediato (barca <-> pirata a piedi).
func imposta_bersaglio(nuovo: Node3D) -> void:
	bersaglio = nuovo
	_aggiorna(0.0, true)


func _aggiorna(delta: float, immediato: bool) -> void:
	if bersaglio == null:
		return
	var yaw := bersaglio.rotation.y
	# Dietro la barca = direzione +Z ruotata dello yaw, piu' l'altezza.
	var dietro := Vector3(sin(yaw), 0.0, cos(yaw))
	var meta := bersaglio.global_position + dietro * distanza + Vector3(0, altezza, 0)
	if immediato:
		global_position = meta
	else:
		var t := 1.0 - exp(-velocita * delta)
		global_position = global_position.lerp(meta, t)
	# Guarda la barca e un po' oltre la prua (cosi' si vede dove si va).
	var avanti := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var guarda := bersaglio.global_position + Vector3(0, 1.2, 0) + avanti * 4.0
	if global_position.distance_squared_to(guarda) > 0.0001:
		look_at(guarda, Vector3.UP)
