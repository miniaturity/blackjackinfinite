@abstract class_name TableCard
extends Card

@export var description := ""
@export var rarity_wt := 10

@abstract func modify_target(current: int) -> int
