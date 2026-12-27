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
	check(barca.get_node_or_null("Scuia") != null, "scia della barca presente")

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

	# Attracco: barca vicino al molo + E -> scende il pirata, camera su di lui.
	var persona: Node3D = main.get_node_or_null("Persona")
	check(persona != null and not bool(persona.get("attivo")),
		"pirata presente ma non attivo")
	if persona != null and molo != null:
		var posto: Vector3 = (molo as Node3D).global_position \
			+ (molo as Node3D).global_transform.basis * Vector3(3.2, 0, 3.1)
		barca.global_position = Vector3(posto.x, 0.3, posto.z)
		main.call("_premi_e")
		check(bool(barca.get("attraccata")), "E attracca la barca al molo")
		check(bool(persona.get("attivo")) and persona.visible,
			"E fa scendere il pirata sul molo")
		check(cam.get("bersaglio") == persona, "la telecamera segue il pirata")

		# Cammino verso l'isola lungo il molo per 1 secondo simulato.
		var verso_isola := isola.global_position - persona.global_position
		verso_isola.y = 0.0
		verso_isola = verso_isola.normalized()
		var p0: Vector3 = persona.global_position
		for i in 60:
			persona.call("passo", 1.0 / 60.0, verso_isola)
		check(persona.global_position.distance_to(p0) > 2.5, "il pirata cammina")
		check(persona.position.y > 0.8, "il pirata resta sul suolo (molo/isola)")

		# Le casse bloccano il cammino: niente passi attraverso i mobili.
		var cassa1: Node3D = molo.get_node("Cassa1")
		persona.global_position = cassa1.global_position + Vector3(0.5, 0, 0)
		var verso_cassa := cassa1.global_position - persona.global_position
		verso_cassa.y = 0.0
		for i in 30:
			persona.call("passo", 1.0 / 60.0, verso_cassa.normalized())
		var dist_cassa := Vector2(persona.position.x - cassa1.global_position.x,
			persona.position.z - cassa1.global_position.z).length()
		check(dist_cassa >= 1.15, "il pirata non attraversa le casse")

		# Risalita: pirata vicino alla barca + E.
		persona.global_position = barca.global_position + Vector3(1, 1.5, 0)
		main.call("_premi_e")
		check(not bool(barca.get("attraccata")) and not bool(persona.get("attivo")),
			"E risale sulla barca")
		check(cam.get("bersaglio") == barca, "la telecamera torna sulla barca")

	# Quote del terreno dell'isola.
	if isola != null:
		var q_centro: float = isola.call("quota", isola.global_position)
		check(absf(q_centro - 1.85) < 0.01, "quota prato al centro dell'isola")
		var q_riva: float = isola.call("quota", isola.global_position + Vector3(12, 0, 0))
		check(q_riva > 0.2 and q_riva < 0.6, "quota spiaggia vicino alla riva")

	# Isole grandi: gruppo, quota e limite di cammino sull'isola piu' vicina.
	check(main.get_tree().get_nodes_in_group("isole").size() >= 3,
		"tre isole nel mondo")
	var grande: Node3D = main.get_node_or_null("IsolaGrande")
	var pirata: Node3D = main.get_node_or_null("Persona")
	if grande != null and pirata != null:
		var q_grande: float = grande.call("quota", grande.global_position)
		check(absf(q_grande - 3.7) < 0.01, "quota centro isola grande (scala y 2.0)")
		# Spiaggia: barca vicino alla riva grande + E -> sbarco sulla sabbia.
		barca.global_position = grande.global_position + Vector3(33, 0.3, 0)
		main.call("_premi_e")
		check(bool(barca.get("attraccata")) and bool(pirata.get("attivo")),
			"E arena la barca e sbarca sulla spiaggia")
		check(pirata.position.y > 0.2, "il pirata nasce sulla sabbia")
		pirata.global_position = barca.global_position + Vector3(1, 1.5, 0)
		main.call("_premi_e")
		check(not bool(barca.get("attraccata")), "E risale anche dalla spiaggia")
		pirata.global_position = grande.global_position + Vector3(40, 2, 0)
		pirata.call("passo", 1.0 / 60.0, Vector3.ZERO)
		var d_grande := Vector2(pirata.position.x - grande.position.x,
			pirata.position.z - grande.position.z).length()
		check(d_grande <= 34.5, "cammino limitato all'isola grande vicina")
		# Salto: 0.2 s dopo il lancio il pirata e' piu' alto del suolo.
		for i in 30:
			pirata.call("passo", 1.0 / 60.0, Vector3.ZERO)
		var y0: float = pirata.position.y
		for i in 12:
			pirata.call("passo", 1.0 / 60.0, Vector3.ZERO, 4.3, true)
		check(pirata.position.y > y0 + 0.3, "il pirata salta")
		for i in 40:
			pirata.call("passo", 1.0 / 60.0, Vector3.ZERO)
		# Corsa: a 7 m/s per 1 s fa piu' strada che camminando.
		var verso_centro := grande.global_position - pirata.global_position
		verso_centro.y = 0.0
		var p_corsa: Vector3 = pirata.global_position
		for i in 60:
			pirata.call("passo", 1.0 / 60.0, verso_centro.normalized(), 7.0)
		check(pirata.global_position.distance_to(p_corsa) > 5.0,
			"il pirata corre (passo a 7 m/s)")

	main.queue_free()
	await process_frame
