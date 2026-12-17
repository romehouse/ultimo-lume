extends SceneTree
## Test di fumo del prototipo. Si esegue con Godot headless:
##   godot --headless --path . --fixed-fps 60 --script res://tests/smoke_test.gd
## Usa la scena main vera e simula input, spostamenti e una giornata completa.

var _passed: int = 0
var _failed: int = 0

var _main: Main
var _hud: GameHUD
var _player: PlayerController
var _state: GameState
var _sales: SalesCounter


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("=== L'ULTIMO LUME · smoke test ===")
	await process_frame
	_test_game_state()
	_test_input_map()
	await _test_scene_flow()
	print("=== RISULTATO: %d controlli superati, %d falliti ===" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func _test_game_state() -> void:
	_section("Stato di gioco (logica pura)")
	var s := GameState.new()
	s.begin_day()
	_check(
		s.day == 1 and s.day_active and is_equal_approx(s.time_left, GameState.DAY_LENGTH) and s.cabinet_stock == 8 and s.money == 0,
		"begin_day prepara giorno 1, timer, scorte e cassa"
	)

	for _i in range(GameState.CABINET_STOCK_PER_DAY):
		s.take_cabinet_kit()
	var exhausted: Dictionary = s.take_cabinet_kit()
	_check(
		s.crystal == 8 and s.essence == 8 and s.cabinet_stock == 0 and not bool(exhausted.get("ok", true)),
		"L'armadio consegna 8 kit e poi si esaurisce"
	)

	for _i in range(8):
		s.craft_lamp()
	var no_ingredients: Dictionary = s.craft_lamp()
	_check(
		s.raw_lamp == 8 and s.crafted_today == 8 and s.crystal == 0 and s.essence == 0 and not bool(no_ingredients.get("ok", true)),
		"Il banco crea 8 Lumi grezzi e consuma gli ingredienti"
	)

	for _i in range(8):
		s.pack_lamp()
	var no_raw: Dictionary = s.pack_lamp()
	_check(
		s.packed_lamp == 8 and s.packed_today == 8 and s.raw_lamp == 0 and not bool(no_raw.get("ok", true)),
		"L'imballaggio crea 8 Lumi confezionati"
	)

	for _i in range(8):
		s.sell_lamp()
	var no_packed: Dictionary = s.sell_lamp()
	_check(
		s.money == 192 and s.earned_today == 192 and s.sold_today == 8 and s.served_today == 8 and s.packed_lamp == 0 and not bool(no_packed.get("ok", true)),
		"Le 8 vendite incassano 192 euro e consumano i Lumi"
	)

	s.register_lost_customer()
	_check(s.lost_today == 1, "Il cliente perso viene registrato")

	s.start_next_day()
	_check(
		s.day == 2 and s.money == 192 and s.earned_today == 0 and s.time_left == GameState.DAY_LENGTH and s.day_active
		and s.crystal == 0 and s.packed_lamp == 0 and s.cabinet_stock == 8 and s.sold_today == 0 and s.lost_today == 0,
		"start_next_day conserva la cassa ma azzera timer, inventario e statistiche"
	)

	_check(s.tick(GameState.DAY_LENGTH - 5.0) == false and is_equal_approx(s.time_left, 5.0), "tick riduce il timer senza chiudere la giornata")
	_check(s.tick(6.0) == true and is_equal_approx(s.time_left, 0.0) and not s.day_active, "tick a zero chiude la giornata")
	_check(s.tick(1.0) == false, "tick non chiude due volte la stessa giornata")
	s.register_lost_customer()
	var summary: Dictionary = s.finish_day()
	_check(
		int(summary.get("day", 0)) == 2 and int(summary.get("money", 0)) == 192 and int(summary.get("earned_today", -1)) == 0
		and int(summary.get("lost_today", 0)) == 1 and int(summary.get("sold_today", -1)) == 0,
		"finish_day restituisce il riepilogo della giornata"
	)


func _test_input_map() -> void:
	_section("Mappa input")
	var expected := {
		"move_forward": KEY_W,
		"move_back": KEY_S,
		"move_left": KEY_A,
		"move_right": KEY_D,
		"jump": KEY_SPACE,
		"sprint": KEY_SHIFT,
		"interact": KEY_E,
		"pause": KEY_ESCAPE,
	}
	var all_ok: bool = true
	for action in expected.keys():
		var action_name: String = str(action)
		if not InputMap.has_action(action_name):
			all_ok = false
			print("    azione mancante: ", action_name)
			continue
		var events: Array = InputMap.action_get_events(action_name)
		if events.is_empty():
			all_ok = false
			print("    azione senza eventi: ", action_name)
			continue
		var key_event: InputEventKey = events[0] as InputEventKey
		if key_event == null or key_event.physical_keycode != int(expected[action]):
			all_ok = false
			print("    tasto errato per: ", action_name)
	_check(all_ok, "8 azioni (WASD, salto, corsa, E, Esc) mappate con i tasti corretti")


func _test_scene_flow() -> void:
	_section("Avvio scena e titolo")
	var packed: PackedScene = load("res://scenes/main.tscn") as PackedScene
	_main = packed.instantiate() as Main
	root.add_child(_main)
	await _frames(3)
	_hud = _main.get_node("HUD") as GameHUD
	_player = _main.get_node("Player") as PlayerController
	_state = _main.state
	_sales = _main.world.sales_counter

	_check(_main.mode == Main.Mode.TITLE and not _state.day_active, "La scena parte dal titolo con giornata inattiva")
	_check(_hud._title_overlay.visible and not _hud._gameplay.visible, "Overlay titolo visibile e HUD di gioco nascosta")
	_check(_find_button("Apri la bottega") != null, "Pulsante 'Apri la bottega' presente")

	var cabinet_count: int = 0
	var workbench_count: int = 0
	var packaging_count: int = 0
	var sales_count: int = 0
	for node in get_nodes_in_group("stations"):
		if node is IngredientCabinet:
			cabinet_count += 1
		elif node is WorkbenchStation:
			workbench_count += 1
		elif node is PackagingStation:
			packaging_count += 1
		elif node is SalesCounter:
			sales_count += 1
	_check(
		_main._stations.size() == 4 and cabinet_count == 1 and workbench_count == 1 and packaging_count == 1 and sales_count == 1,
		"La stanza contiene armadio, banco da lavoro, imballaggio e banco vendita"
	)

	_section("Inizio giornata con Invio")
	await _tap_key(KEY_ENTER)
	_check(_main.mode == Main.Mode.PLAYING and _state.day_active and _state.day == 1, "Invio apre la bottega e avvia il giorno 1")
	_check(_state.time_left > 118.0 and _state.time_left <= GameState.DAY_LENGTH, "Il timer parte da 120 secondi")
	_check(_player.controls_enabled and _hud._gameplay.visible and not _hud._title_overlay.visible, "Controlli attivi, HUD visibile, titolo nascosto")

	_section("Movimento, salto e mouse")
	_player.reset_to_spawn()
	await _frames(20)
	_check(_player.is_on_floor(), "Il giocatore cade sul pavimento della stanza")

	var start_x: float = _player.global_position.x
	var start_z: float = _player.global_position.z
	Input.action_press("move_forward")
	await _frames(30)
	Input.action_release("move_forward")
	await _frames(3)
	var moved_forward: float = start_z - _player.global_position.z
	_check(moved_forward > 0.8 and absf(_player.global_position.x - start_x) < 0.15, "WASD/azione move_forward sposta il giocatore in avanti")

	_player.reset_to_spawn()
	await _frames(20)
	var ground_y: float = _player.global_position.y
	_set_key(KEY_SPACE, true)
	var max_y: float = ground_y
	for _i in range(30):
		await process_frame
		max_y = maxf(max_y, _player.global_position.y)
	_set_key(KEY_SPACE, false)
	await _frames(3)
	_check(max_y > ground_y + 0.15, "Spazio fa saltare il CharacterBody3D")

	var yaw_before: float = _player.rotation.y
	_player.apply_look(Vector2(120.0, 0.0))
	_check(_player.rotation.y < yaw_before - 0.1, "Il movimento orizzontale del mouse ruota la vista")
	_player.apply_look(Vector2(0.0, -100000.0))
	_check(_player._pitch <= deg_to_rad(85.0) + 0.001 and _player._pitch > deg_to_rad(80.0), "L'inclinazione verso l'alto è limitata a 85 gradi")
	_player.apply_look(Vector2(0.0, 100000.0))
	_check(_player._pitch >= deg_to_rad(-85.0) - 0.001 and _player._pitch < deg_to_rad(-80.0), "L'inclinazione verso il basso è limitata a -85 gradi")
	_player.reset_to_spawn()
	await _frames(5)

	_section("Armadio delle forniture")
	await _move_player(Vector3(3.2, 0.05, -3.9))
	_check(_main._nearest is IngredientCabinet, "Vicino all'armadio compare la stazione giusta")
	_check(_hud._prompt_panel.visible and _hud._prompt_label.text.contains("Prendi Cristallo + Essenza"), "Il prompt mostra l'azione dell'armadio")
	_check(_hud._prompt_available, "Il prompt dell'armadio è attivo")
	for _i in range(3):
		await _tap_key(KEY_E)
	_check(_state.crystal == 3 and _state.essence == 3 and _state.cabinet_stock == 5, "Tre pressioni di E danno 3 Cristalli, 3 Essenze e scalano le scorte a 5")
	_check(_hud._inv_count_labels["crystal"].text == "× 3" and _hud._stock_label.text == "5 / 8", "HUD aggiorna inventario e scorte")

	_section("Banco da lavoro")
	await _move_player(Vector3(-3.3, 0.05, -3.35))
	_check(_main._nearest is WorkbenchStation, "Vicino al tavolo compare il banco da lavoro")
	_check(_hud._prompt_panel.visible and _hud._prompt_label.text.contains("Assembla Lume grezzo") and _hud._prompt_available, "Il prompt propone di assemblare il Lume grezzo")
	for _i in range(3):
		await _tap_key(KEY_E)
	_check(_state.raw_lamp == 3 and _state.crystal == 0 and _state.essence == 0 and _state.crafted_today == 3, "Tre Lumi grezzi assemblati con Cristallo + Essenza")
	await _frames(2)
	_check(not _hud._prompt_available and _hud._prompt_label.text.contains("servono Cristallo + Essenza"), "Senza ingredienti il prompt diventa inattivo")
	await _tap_key(KEY_E)
	_check(_state.raw_lamp == 3 and _hud._toast_label.text.contains("Servono 1 Cristallo grezzo"), "E senza ingredienti mostra un messaggio di errore")

	_section("Stazione d'imballaggio")
	await _move_player(Vector3(-4.15, 0.05, 0.25))
	_check(_main._nearest is PackagingStation, "Vicino al banco laterale compare l'imballaggio")
	_check(_hud._prompt_panel.visible and _hud._prompt_label.text.contains("Confeziona Lume grezzo") and _hud._prompt_available, "Il prompt propone di confezionare il Lume")
	for _i in range(3):
		await _tap_key(KEY_E)
	_check(_state.raw_lamp == 0 and _state.packed_lamp == 3 and _state.packed_today == 3, "Tre Lumi grezzi diventano 3 Lumi confezionati")
	await _frames(2)
	_check(not _hud._prompt_available and _hud._prompt_label.text.contains("serve 1 Lume grezzo"), "Senza Lumi grezzi il prompt dell'imballaggio è inattivo")
	_check(_hud._inv_count_labels["packed_lamp"].text == "× 3", "L'inventario mostra 3 Lumi confezionati")

	_section("Cliente e banco vendita")
	await _move_player(Vector3(3.7, 0.05, 1.45))
	_check(_main._nearest is SalesCounter, "Vicino al bancone compare il banco vendita")
	var customer_arrived: bool = await _wait_for_customer(700)
	_check(customer_arrived, "Un cliente arriva al banco dopo il campanello")
	await _frames(2)
	_check(_hud._prompt_visible and _hud._prompt_label.text.contains("Consegna Lume confezionato") and _hud._prompt_available, "Con cliente e Lume pronto il prompt permette la consegna")
	await _tap_key(KEY_E)
	await _frames(2)
	_check(_state.packed_lamp == 2 and _state.money == 24 and _state.earned_today == 24 and _state.sold_today == 1 and _state.served_today == 1, "La consegna incassa 24 euro e scala un Lume confezionato")
	_check(_hud._toast_label.text.contains("Venduto! +€24") and _hud._money_label.text == "€ 24" and _hud._earned_label.text == "+€ 24", "HUD e messaggio confermano la vendita")
	_check(not _sales.has_waiting_customer(), "Dopo la vendita il cliente se ne va")
	await _frames(2)
	_check(_hud._prompt_label.text.contains("nessun cliente"), "Senza cliente il prompt del banco vendita cambia")
	await _tap_key(KEY_E)
	_check(_state.money == 24 and _state.packed_lamp == 2 and _hud._toast_label.text.contains("Nessun cliente al banco"), "E senza cliente non vende nulla")

	var second_arrived: bool = await _wait_for_customer(700)
	_check(second_arrived, "Un secondo cliente arriva al banco")
	_sales._wait_left = 0.02
	await _frames(5)
	_check(_state.lost_today == 1 and not _sales.has_waiting_customer() and _state.money == 24, "Se il cliente aspetta troppo se ne va e conta come perso")
	_check(_hud._toast_label.text.contains("se n'è andato senza il Lume"), "Un messaggio avvisa del cliente perso")

	var third_arrived: bool = await _wait_for_customer(700)
	_check(third_arrived, "Un terzo cliente arriva prima della chiusura")

	_section("Pausa")
	await _tap_key(KEY_ESCAPE)
	_check(get_tree_paused() and _main.mode == Main.Mode.PAUSED, "Esc mette in pausa la giornata")
	_check(_hud._pause_overlay.visible and not _hud._gameplay.visible and _find_button("Riprendi") != null and _find_button("Esci dal prototipo") != null, "Overlay di pausa con pulsanti Riprendi ed Esci")
	var paused_time: float = _state.time_left
	var paused_wait: float = _sales._wait_left
	await _frames(30)
	_check(is_equal_approx(_state.time_left, paused_time) and is_equal_approx(_sales._wait_left, paused_wait), "In pausa né il timer né l'attesa del cliente avanzano")
	var resume_button: Button = _find_button("Riprendi")
	resume_button.pressed.emit()
	await _frames(4)
	_check(not get_tree_paused() and _main.mode == Main.Mode.PLAYING and _player.controls_enabled and _hud._gameplay.visible, "Il pulsante Riprendi riattiva la giornata")
	_check(_sales.has_waiting_customer(), "Il cliente resta al banco dopo la pausa")

	_section("Fine giornata e riepilogo")
	var lost_before: int = _state.lost_today
	_state.time_left = 0.02
	var ended: bool = false
	for _i in range(30):
		await process_frame
		if _main.mode == Main.Mode.DAY_END:
			ended = true
			break
	_check(ended and not _state.day_active and is_equal_approx(_state.time_left, 0.0), "Allo scadere del timer la giornata finisce")
	_check(_state.lost_today == lost_before + 1 and not _sales.has_waiting_customer(), "Il cliente ancora in attesa alla chiusura conta come perso")
	_check(_hud._summary_overlay.visible and not _hud._gameplay.visible and _hud._toast_panel.visible == false, "Compare il riepilogo al posto della HUD")
	_check(_hud._summary_earned.text == "+€ 24" and _hud._summary_cash.text == "€ 24", "Il riepilogo mostra incasso di giornata e cassa totale")
	_check(_hud._summary_eyebrow.text.contains("GIORNATA 1") and _hud._summary_next_button.text.contains("giorno 2"), "Titoli del riepilogo pronti per il giorno successivo")
	_check(
		_hud._summary_stat_labels["sold_today"].text == "1"
		and _hud._summary_stat_labels["served_today"].text == "1"
		and _hud._summary_stat_labels["lost_today"].text == "2"
		and _hud._summary_stat_labels["crafted_today"].text == "3"
		and _hud._summary_stat_labels["packed_today"].text == "3"
		and _hud._summary_stat_labels["unsold_lamp"].text == "2",
		"Le sei statistiche del riepilogo corrispondono alla partita"
	)
	await _frames(15)
	_check(_main.mode == Main.Mode.DAY_END and is_equal_approx(_state.time_left, 0.0) and _state.lost_today == 2, "La giornata chiusa non avanza oltre")
	_check(not _player.controls_enabled, "I controlli sono bloccati durante il riepilogo")

	_section("Nuova giornata")
	await _tap_key(KEY_ENTER, 3)
	_check(_main.mode == Main.Mode.PLAYING and _state.day == 2 and _state.day_active, "Invio dal riepilogo apre il giorno 2")
	_check(_state.money == 24 and _state.earned_today == 0 and _state.sold_today == 0 and _state.lost_today == 0 and _state.crafted_today == 0, "La cassa resta, le statistiche ripartono da zero")
	_check(_state.time_left > 118.0 and _state.crystal == 0 and _state.packed_lamp == 0 and _state.cabinet_stock == 8, "Timer, inventario e scorte sono ripristinati")
	_check(not _hud._summary_overlay.visible and _hud._gameplay.visible and _hud._day_label.text == "GIORNO 2" and _hud._money_label.text == "€ 24", "HUD aggiornata per il nuovo giorno")
	_check(not _sales.has_waiting_customer() and _player.controls_enabled, "Il banco vendita riparte vuoto e i controlli sono attivi")
	_check(absf(_player.global_position.z - _player.spawn_position.z) < 0.2, "Il giocatore torna al punto di partenza")

	await _move_player(Vector3(3.2, 0.05, -3.9))
	await _tap_key(KEY_E)
	_check(_state.crystal == 1 and _state.essence == 1 and _state.cabinet_stock == 7, "Nel giorno 2 l'armadio torna utilizzabile")

	root.remove_child(_main)
	_main.queue_free()
	await _frames(3)


func _check(condition: bool, label: String) -> void:
	if condition:
		_passed += 1
		print("  [OK] ", label)
	else:
		_failed += 1
		print("  [FAIL] ", label)


func _section(title: String) -> void:
	print("-- ", title)


func _frames(count: int) -> void:
	for _i in range(count):
		await process_frame


func _set_key(keycode: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = pressed
	Input.parse_input_event(event)


func _tap_key(keycode: int, hold_frames: int = 2) -> void:
	_set_key(keycode, true)
	await _frames(hold_frames)
	_set_key(keycode, false)
	await _frames(2)


func _move_player(target: Vector3) -> void:
	_player.global_position = target
	_player.velocity = Vector3.ZERO
	await _frames(4)


func _wait_for_customer(max_frames: int) -> bool:
	var waited: int = 0
	while not _sales.has_waiting_customer() and waited < max_frames:
		await process_frame
		waited += 1
	return _sales.has_waiting_customer()


func _find_button(prefix: String) -> Button:
	for node in _hud.find_children("*", "Button", true, false):
		var button := node as Button
		if button != null and button.text.begins_with(prefix):
			return button
	return null


func get_tree_paused() -> bool:
	return paused
