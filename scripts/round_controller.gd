class_name RoundController
extends Resource

const CARD_POOL: Array[PowerCard] = []
	
const Table = CardSystem.Table
const Hand = CardSystem.Hand

var table: Table
var player_hand: Hand
var dealer_hand: Hand

func _init() -> void:
	table = Table.new()
	player_hand = Hand.new(table)
	dealer_hand = Hand.new(table)

func get_weighted_random_card() -> Card:
	var total_weight: float = 0.0
	for card in CARD_POOL:
		total_weight += card.rarity_wt
	
	var roll: float = randf_range(0.0, total_weight)
	var cursor: float = 0.0
	
	for i in range(CARD_POOL.size()):
		cursor += CARD_POOL[i].rarity_wt
		if roll <= cursor:
			return CARD_POOL[i]
			
	return CARD_POOL.back()
	
	
