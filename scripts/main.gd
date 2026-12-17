class_name Main
extends Node3D
## Coordinatore del prototipo: titolo, giornata, pausa, interazioni, vendita e riepilogo.

enum Mode { TITLE, PLAYING, PAUSED, DAY_END }

@onready var world: WorkshopWorld = $World as WorkshopWorld
@onready var player: PlayerController = $Player as PlayerController
@onready var hud: GameHUD = $HUD as GameHUD

var state: GameState = GameState.new()
var mode: int = Mode.TITLE
var _stations: Array[Station] = []
var _nearest: Station = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	state.changed.connect(_on_state_changed)
	hud.start_requested.connect(_on_start_requested)
	hud.next_day_requested.connect(_on_next_day_requested)
	hud.resume_requested.connect(_on_resume_requested)
	hud.quit_requested.connect(_on_quit_requested)
	if world.sales_counter != null:
		world.sales_counter.notice.connect(hud.show_toast)
	_collect_stations()
	hud.refresh(state)
	hud.update_timer(state.time_left, GameState.DAY_LENGTH)
	_enter_title()


func _collect_stations() -> void:
	_stations.clear()
	for node in get_tree().get_nodes_in_group("stations"):
		if node is Station and world.is_ancestor_of(node):
			_stations.append(node as Station)


func _enter_title() -> void:
	mode = Mode.TITLE
	get_tree().paused = false
	player.controls_enabled = false
	_clear_focus()
	hud.show_title()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _begin_day(next_day: bool) -> void:
	if next_day:
		state.start_next_day()
	else:
		state.begin_day()
	if world.sales_counter != null:
		world.sales_counter.begin_day(state)
	player.reset_to_spawn()
	player.controls_enabled = true
	mode = Mode.PLAYING
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_clear_focus()
	hud.show_game()
	hud.update_timer(state.time_left, GameState.DAY_LENGTH)
	hud.show_toast("Giorno %d — La bottega è aperta!" % state.day, "gold")


func _process(delta: float) -> void:
	if mode != Mode.PLAYING:
		return
	if state.tick(delta):
		_finish_day()
		return
	hud.update_timer(state.time_left, GameState.DAY_LENGTH)
	_update_nearest_station()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if mode == Mode.PLAYING:
			_pause_game()
		elif mode == Mode.PAUSED:
			_resume_game()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		if mode == Mode.TITLE:
			_on_start_requested()
		elif mode == Mode.DAY_END:
			_on_next_day_requested()
	elif event.is_action_pressed("interact"):
		if mode == Mode.PLAYING and _nearest != null:
			_interact_with(_nearest)
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		var mouse_button: InputEventMouseButton = event as InputEventMouseButton
		if mode == Mode.PLAYING and mouse_button.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _update_nearest_station() -> void:
	var player_position: Vector3 = player.global_position
	var best: Station = null
	var best_distance: float = INF
	for station in _stations:
		if not is_instance_valid(station):
			continue
		var offset: Vector3 = station.global_position - player_position
		offset.y = 0.0
		var distance: float = offset.length()
		if distance <= station.interaction_radius and distance < best_distance:
			best_distance = distance
			best = station

	if best != _nearest:
		if _nearest != null and is_instance_valid(_nearest):
			_nearest.set_focused(false)
		_nearest = best
		if _nearest != null:
			_nearest.set_focused(true)

	if _nearest != null:
		hud.set_prompt(_nearest.get_prompt(state), _nearest.is_available(state))
	else:
		hud.set_prompt("", false)


func _clear_focus() -> void:
	if _nearest != null and is_instance_valid(_nearest):
		_nearest.set_focused(false)
	_nearest = null
	hud.set_prompt("", false)


func _interact_with(station: Station) -> void:
	var result: Dictionary = station.use(state)
	var message: String = str(result.get("message", ""))
	var tone: String = str(result.get("tone", "info"))
	if not message.is_empty():
		hud.show_toast(message, tone)


func _pause_game() -> void:
	if mode != Mode.PLAYING:
		return
	mode = Mode.PAUSED
	get_tree().paused = true
	player.controls_enabled = false
	_clear_focus()
	hud.show_pause()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _resume_game() -> void:
	if mode != Mode.PAUSED:
		return
	mode = Mode.PLAYING
	get_tree().paused = false
	player.controls_enabled = true
	hud.show_game()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _finish_day() -> void:
	if mode != Mode.PLAYING:
		return
	if world.sales_counter != null:
		world.sales_counter.close_day(state)
	var summary: Dictionary = state.finish_day()
	mode = Mode.DAY_END
	player.controls_enabled = false
	_clear_focus()
	hud.update_timer(0.0, GameState.DAY_LENGTH)
	hud.refresh(state)
	hud.show_summary(summary)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_state_changed() -> void:
	if hud != null:
		hud.refresh(state)


func _on_start_requested() -> void:
	if mode == Mode.TITLE:
		_begin_day(false)


func _on_next_day_requested() -> void:
	if mode == Mode.DAY_END:
		_begin_day(true)


func _on_resume_requested() -> void:
	_resume_game()


func _on_quit_requested() -> void:
	get_tree().quit()
