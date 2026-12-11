@abstract class_name PowerCard
extends Card

@export var description: String = ""
@export var rarity_wt: int = 10

@abstract func modify_value(current_value: int, target_card: ValueCard) -> int

func can_attach_to(target_card: ValueCard) -> bool:
	return target_card != null
