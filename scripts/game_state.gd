class_name GameState
extends RefCounted
## Stato logico del prototipo, senza nodi: denaro, inventario, scorte, timer e statistiche.
## Tutte le azioni di gioco restituiscono un dizionario {ok, message, tone}.

signal changed

const DAY_LENGTH: float = 120.0
const SELL_PRICE: int = 24
const CABINET_STOCK_PER_DAY: int = 8
const LOW_TIME_SECONDS: float = 20.0

var day: int = 1
var money: int = 0
var earned_today: int = 0
var time_left: float = DAY_LENGTH
var day_active: bool = false

var crystal: int = 0
var essence: int = 0
var raw_lamp: int = 0
var packed_lamp: int = 0
var cabinet_stock: int = CABINET_STOCK_PER_DAY

var crafted_today: int = 0
var packed_today: int = 0
var sold_today: int = 0
var served_today: int = 0
var lost_today: int = 0


## Azzera la giornata corrente. Il denaro in cassa resta.
func begin_day() -> void:
	time_left = DAY_LENGTH
	day_active = true
	crystal = 0
	essence = 0
	raw_lamp = 0
	packed_lamp = 0
	cabinet_stock = CABINET_STOCK_PER_DAY
	earned_today = 0
	crafted_today = 0
	packed_today = 0
	sold_today = 0
	served_today = 0
	lost_today = 0
	changed.emit()


func start_next_day() -> void:
	day += 1
	begin_day()


## Fa scorrere il timer. Restituisce true nel momento in cui il tempo finisce.
func tick(delta: float) -> bool:
	if not day_active:
		return false
	if time_left > 0.0:
		time_left = maxf(time_left - delta, 0.0)
	if time_left <= 0.0:
		time_left = 0.0
		day_active = false
		return true
	return false


## Chiude la giornata e prepara i dati per il riepilogo.
func finish_day() -> Dictionary:
	day_active = false
	time_left = 0.0
	changed.emit()
	return {
		"day": day,
		"earned_today": earned_today,
		"money": money,
		"sold_today": sold_today,
		"served_today": served_today,
		"lost_today": lost_today,
		"crafted_today": crafted_today,
		"packed_today": packed_today,
		"unsold_lamp": raw_lamp + packed_lamp,
		"cabinet_stock": cabinet_stock,
	}


func take_cabinet_kit() -> Dictionary:
	if cabinet_stock <= 0:
		return _result(false, "Scorte esaurite. L'armadio si riempie domani.", "error")
	cabinet_stock -= 1
	crystal += 1
	essence += 1
	changed.emit()
	return _result(true, "Presi: 1 Cristallo grezzo + 1 Essenza di lucciole.", "info")


func craft_lamp() -> Dictionary:
	if crystal < 1 or essence < 1:
		if crystal < 1 and essence < 1:
			return _result(false, "Servono 1 Cristallo grezzo e 1 Essenza di lucciole.", "error")
		if crystal < 1:
			return _result(false, "Manca 1 Cristallo grezzo. Prendilo dall'armadio.", "error")
		return _result(false, "Manca 1 Essenza di lucciole. Prendila dall'armadio.", "error")
	crystal -= 1
	essence -= 1
	raw_lamp += 1
	crafted_today += 1
	changed.emit()
	return _result(true, "Lume grezzo assemblato. Ora confezionalo.", "success")


func pack_lamp() -> Dictionary:
	if raw_lamp < 1:
		return _result(false, "Serve 1 Lume grezzo. Assembla prima al banco da lavoro.", "error")
	raw_lamp -= 1
	packed_lamp += 1
	packed_today += 1
	changed.emit()
	return _result(true, "Lume confezionato. Pronto per la vendita.", "success")


func sell_lamp() -> Dictionary:
	if packed_lamp < 1:
		return _result(false, "Serve 1 Lume confezionato. Confezionalo prima.", "error")
	packed_lamp -= 1
	money += SELL_PRICE
	earned_today += SELL_PRICE
	sold_today += 1
	served_today += 1
	changed.emit()
	var result: Dictionary = _result(true, "Venduto! +€%d" % SELL_PRICE, "gold")
	result["amount"] = SELL_PRICE
	return result


## Registra un cliente andato via senza acquisto.
func register_lost_customer() -> void:
	lost_today += 1
	changed.emit()


func get_total_items() -> int:
	return crystal + essence + raw_lamp + packed_lamp


func _result(ok: bool, message: String, tone: String) -> Dictionary:
	return {"ok": ok, "message": message, "tone": tone}
