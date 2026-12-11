@abstract class_name Card
extends Resource

@export var title: String = ""

@abstract func get_card_name() -> String

func _to_string() -> String:
	return get_name()
