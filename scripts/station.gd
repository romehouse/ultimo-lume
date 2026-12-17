class_name Station
extends Node3D
## Base comune per i punti interattivi della bottega.
## Main sceglie la stazione più vicina e le chiede prompt, disponibilità e azione.

@export var title: String = "Stazione"
@export var interaction_radius: float = 2.0


func _enter_tree() -> void:
	add_to_group("stations")


func get_prompt(_state: GameState) -> String:
	return title


func is_available(_state: GameState) -> bool:
	return true


func use(_state: GameState) -> Dictionary:
	return _result(false, "Nulla da fare qui.", "info")


func set_focused(value: bool) -> void:
	var ring: Node3D = get_node_or_null("FocusRing") as Node3D
	if ring != null:
		ring.visible = value


func _result(ok: bool, message: String, tone: String) -> Dictionary:
	return {"ok": ok, "message": message, "tone": tone}
