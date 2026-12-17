class_name IngredientCabinet
extends Station
## Armadio delle forniture: a ogni uso consegna un kit (1 Cristallo + 1 Essenza).


func get_prompt(state: GameState) -> String:
	if state.cabinet_stock <= 0:
		return "Armadio forniture · scorte esaurite"
	return "Prendi Cristallo + Essenza · scorte %d/%d" % [
		state.cabinet_stock,
		GameState.CABINET_STOCK_PER_DAY,
	]


func is_available(state: GameState) -> bool:
	return state.cabinet_stock > 0


func use(state: GameState) -> Dictionary:
	return state.take_cabinet_kit()
