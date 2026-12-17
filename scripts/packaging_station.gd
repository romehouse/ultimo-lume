class_name PackagingStation
extends Station
## Stazione d'imballaggio: trasforma 1 Lume grezzo in 1 Lume confezionato.


func get_prompt(state: GameState) -> String:
	if state.raw_lamp >= 1:
		return "Confeziona Lume grezzo in Lume pronto"
	return "Imballaggio · serve 1 Lume grezzo"


func is_available(state: GameState) -> bool:
	return state.raw_lamp >= 1


func use(state: GameState) -> Dictionary:
	return state.pack_lamp()
