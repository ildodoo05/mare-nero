extends SceneTree
## Test headless di fase 1: scena principale, pezzi della barca, movimento WASD
## (via muovi(), che e' la stessa funzione che legge i tasti), telecamera.
## Uso: godot --headless --path . --script res://tests/test_runner.gd
## Exit code 1 se un controllo fallisce (gli errori di Godot da soli danno 0).

var passed := 0
var failed := 0


func _initialize() -> void:
	await run_tests()
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s" % label)


func run_tests() -> void:
	var scena: PackedScene = load("res://scenes/main.tscn")
	check(scena != null, "main.tscn si carica")
	if scena == null:
		return
	var main: Node = scena.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	var oceano: Node = main.get_node_or_null("Mare/Oceano")
	check(oceano != null and oceano.get("mesh") != null, "oceano presente con mesh")

	var barca: Node3D = main.get_node_or_null("Barca")
	check(barca != null, "barca presente")
	if barca == null:
		main.queue_free()
		return
	check(barca.get_node_or_null("ParteVisiva/ModelloBarca") != null,
		"barca GLB di Sculta istanziata nella scena barca")

	# Modelli Sculta: GLB caricabili e molo con casse nella scena principale.
	for percorso in ["res://assets/models/barca.glb", "res://assets/models/molo.glb",
			"res://assets/models/cassa.glb"]:
		check(load(percorso) != null, "GLB si carica: " + percorso)
	var molo: Node = main.get_node_or_null("Molo")
	check(molo != null and molo.get_node_or_null("Cassa1") != null
		and molo.get_node_or_null("Cassa4") != null,
		"molo presente con le casse")

	# Avanti: W premuto per 2 secondi simulati -> la barca avanza verso -Z.
	var z0 := barca.position.z
	for i in 120:
		barca.call("muovi", 1.0 / 60.0, true, false, false, false)
	check(barca.position.z < z0 - 5.0, "la barca avanza con W")
	check(float(barca.get("velocita")) > 5.0, "velocita' raggiunta con W")

	# Sinistra: con velocita', A gira la prua verso sinistra (yaw positivo).
	var yaw0 := barca.rotation.y
	for i in 30:
		barca.call("muovi", 1.0 / 60.0, true, false, true, false)
	check(barca.rotation.y > yaw0 + 0.1, "la barca gira a sinistra con A")

	# Telecamera: corrente, agganciata, lontana dalla barca.
	var cam: Camera3D = main.get_node_or_null("Telecamera")
	check(cam != null and cam.current, "telecamera presente e corrente")
	if cam != null:
		check(cam.global_position.distance_to(barca.global_position) > 5.0,
			"telecamera segue a distanza dalla barca")

	# Isola: presente nel gruppo, e la barca non la attraversa.
	var isola: Node3D = main.get_node_or_null("Isola")
	check(isola != null, "isola presente nella scena principale")
	if isola != null:
		barca.global_position = isola.global_position
		barca.call("muovi", 1.0 / 60.0, false, false, false, false)
		var dist := Vector2(barca.position.x - isola.position.x,
			barca.position.z - isola.position.z).length()
		check(dist >= 14.5, "la barca viene tenuta fuori dall'isola")

	main.queue_free()
	await process_frame
