class_name CardSystem
extends RefCounted

class CardStack extends RefCounted:
	var cards: Array[Card] = []

	func _init(initial_cards: Array[Card] = []) -> void:
		cards = initial_cards.duplicate()

	func shuffle() -> void:
		cards.shuffle()

	func draw_top() -> Card:
		if cards.is_empty():
			return null
		return cards.pop_back()

	func draw_random() -> Card:
		if cards.is_empty():
			return null
		var idx: int = randi() % cards.size()
		var card: Card = cards[idx]
		cards.remove_at(idx)
		return card

	func add_card(card: Card) -> void:
		if card != null:
			cards.append(card)


class CardSlot extends RefCounted:
	var value_card: ValueCard = null
	var power_cards: Array[PowerCard] = []

	func _init(value: ValueCard = null, powers: Array[PowerCard] = []) -> void:
		value_card = value
		power_cards = powers.duplicate()

	func is_empty() -> bool:
		return value_card == null

	func place_value_from_deck(card: ValueCard) -> bool:
		if card == null or value_card != null:
			return false
		value_card = card
		
		return true

	func place_power(power: PowerCard) -> bool:
		if power == null or value_card == null:
			return false
		if not power.can_attach_to(value_card):
			return false
		power_cards.append(power)
		return true

	func pickup_power(power_i: int) -> PowerCard:
		if power_i < 0 or power_i >= power_cards.size():
			return null
		var card: PowerCard = power_cards[power_i]
		power_cards.remove_at(power_i)
		return card

	func get_effective_value(ace_high: bool = true) -> int:
		if value_card == null:
			return 0
		var total: int = value_card.get_base_blackjack_value(ace_high)
		for power in power_cards:
			total = power.modify_value(total, value_card)
		return total


class Table extends RefCounted:
	var slots: Array[CardSlot] = []

	func _init() -> void:
		slots.append(CardSlot.new())

	func deal_value_to_slot(card: ValueCard, slot_i: int) -> bool:
		if slot_i < 0 or slot_i >= slots.size():
			push_error("Invalid slot index: %d" % slot_i)
			return false
		slots.append(CardSlot.new())
		return slots[slot_i].place_value_from_deck(card)

	func place_power_on_slot(power: PowerCard, slot_i: int) -> bool:
		if slot_i < 0 or slot_i >= slots.size():
			push_error("Invalid slot index: %d" % slot_i)
			return false
		return slots[slot_i].place_power(power)

	func pickup_power_from_slot(slot_i: int, power_i: int) -> PowerCard:
		if slot_i < 0 or slot_i >= slots.size():
			push_error("Invalid slot index: %d" % slot_i)
			return null
		return slots[slot_i].pickup_power(power_i)


class Hand extends RefCounted:
	var cards: Array[PowerCard] = []
	var table: Table

	func _init(c_table: Table, c_cards: Array[PowerCard] = []) -> void:
		table = c_table
		cards = c_cards.duplicate()

	func play_power(hand_i: int, slot_i: int) -> bool:
		if hand_i < 0 or hand_i >= cards.size():
			push_error("Invalid hand index: %d" % hand_i)
			return false

		var power: PowerCard = cards[hand_i]
		if not table.place_power_on_slot(power, slot_i):
			return false

		cards.remove_at(hand_i)
		return true

	func take_power_from_table(slot_i: int, power_i: int) -> bool:
		var power: PowerCard = table.pickup_power_from_slot(slot_i, power_i)
		if power == null:
			return false
		cards.append(power)
		return true
