class_name SalesCounter
extends Station
## Banco vendita: fa arrivare un cliente, lo fa attendere e vende 1 Lume confezionato.
## Il tempo di attesa e i nuovi arrivi scorrono solo quando la giornata è attiva.

signal notice(text: String, tone: String)

const WAIT_TIME: float = 26.0
const FIRST_DELAY: float = 2.6
const GAP_MIN: float = 4.5
const GAP_MAX: float = 7.5
const CUSTOMER_SCENE: PackedScene = preload("res://scenes/customer.tscn")

var _customer: Customer = null
var _state: GameState = null
var _active: bool = false
var _spawn_in: float = FIRST_DELAY
var _wait_left: float = 0.0

var _spawn_point: Vector3 = Vector3(3.7, 0.0, 5.45)
var _wait_point: Vector3 = Vector3(3.7, 0.0, 3.58)
var _look_target: Vector3 = Vector3(3.7, 0.0, 2.4)
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	set_process(true)


## Imposta i punti del percorso del cliente (coordinate world).
func setup(spawn_point: Vector3, wait_point: Vector3, look_target: Vector3) -> void:
	_spawn_point = spawn_point
	_wait_point = wait_point
	_look_target = look_target


func begin_day(state: GameState) -> void:
	_state = state
	_discard_customer()
	_active = true
	_spawn_in = FIRST_DELAY
	_wait_left = 0.0


## Chiude il banco: un cliente ancora in attesa conta come perso.
func close_day(state: GameState) -> void:
	_active = false
	_wait_left = 0.0
	if _customer != null:
		var left_customer: Customer = _customer
		_customer = null
		left_customer.leave_angry()
		state.register_lost_customer()


func has_waiting_customer() -> bool:
	return _customer != null


func get_prompt(state: GameState) -> String:
	if _customer == null:
		return "Banco vendita · nessun cliente"
	if state.packed_lamp >= 1:
		return "Consegna Lume confezionato · +€%d" % GameState.SELL_PRICE
	return "Cliente in attesa · serve un Lume confezionato"


func is_available(state: GameState) -> bool:
	return _customer != null and state.packed_lamp >= 1


func use(state: GameState) -> Dictionary:
	if _customer == null:
		return _result(false, "Nessun cliente al banco. Aspetta il campanello.", "info")
	if state.packed_lamp < 1:
		return _result(false, "Il cliente vuole un Lume confezionato. Non ne hai.", "error")

	var sale: Dictionary = state.sell_lamp()
	var success: bool = bool(sale.get("ok", false))
	if success:
		var buyer: Customer = _customer
		_customer = null
		_wait_left = 0.0
		buyer.leave_happy()
		_schedule_next()
	return sale


func _process(delta: float) -> void:
	if not _active or _state == null:
		return
	if _customer == null:
		_spawn_in -= delta
		if _spawn_in <= 0.0:
			_spawn_customer()
	else:
		_wait_left -= delta
		if _wait_left <= 0.0:
			_timeout_customer()


func _spawn_customer() -> void:
	var parent: Node = get_parent()
	if parent == null:
		return
	var customer: Customer = CUSTOMER_SCENE.instantiate() as Customer
	if customer == null:
		return
	parent.add_child(customer)
	customer.start_visit(_spawn_point, _wait_point, _look_target, _rng.randi_range(0, 4))
	_customer = customer
	_wait_left = WAIT_TIME
	notice.emit("Campanello! Un cliente al banco vendita.", "gold")


func _timeout_customer() -> void:
	if _customer == null:
		return
	var left_customer: Customer = _customer
	_customer = null
	_wait_left = 0.0
	left_customer.leave_angry()
	if _state != null:
		_state.register_lost_customer()
	notice.emit("Il cliente se n'è andato senza il Lume.", "error")
	_schedule_next()


func _schedule_next() -> void:
	_spawn_in = _rng.randf_range(GAP_MIN, GAP_MAX)
	_wait_left = 0.0


func _discard_customer() -> void:
	if _customer != null:
		_customer.queue_free()
		_customer = null
