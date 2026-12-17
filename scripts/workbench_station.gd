class_name WorkbenchStation
extends Station
## Banco da lavoro: unisce 1 Cristallo grezzo e 1 Essenza in 1 Lume grezzo.


func get_prompt(state: GameState) -> String:
	if state.crystal >= 1 and state.essence >= 1:
		return "Assembla Lume grezzo · Cristallo + Essenza"
	return "Banco da lavoro · servono Cristallo + Essenza"


func is_available(state: GameState) -> bool:
	return state.crystal >= 1 and state.essence >= 1


func use(state: GameState) -> Dictionary:
	return state.craft_lamp()
