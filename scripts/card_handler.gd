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
	const BASE_TARGET: int = 21

	var slots: Array[CardSlot] = []
	var dealer_slots: Array[CardSlot] = []
	var table_cards: Array[TableCard] = []

	func _init() -> void:
		# start w/ one slot each
		# will append every placement
		slots.append(CardSlot.new())
		dealer_slots.append(CardSlot.new())

	func _get_side_slots(is_dealer: bool) -> Array[CardSlot]:
		return dealer_slots if is_dealer else slots

	func add_slot(is_dealer: bool = false) -> int:
		var target_slots := _get_side_slots(is_dealer)
		target_slots.append(CardSlot.new())
		return target_slots.size() - 1

	func deal_value_to_slot(card: ValueCard, slot_i: int, is_dealer: bool = false) -> bool:
		var target_slots := _get_side_slots(is_dealer)
		if slot_i < 0 or slot_i >= target_slots.size():
			push_error("Invalid slot index: %d" % slot_i)
			return false
		return target_slots[slot_i].place_value_from_deck(card)

	func deal_value_to_next_slot(card: ValueCard, is_dealer: bool = false) -> bool:
		var target_slots := _get_side_slots(is_dealer)
		for slot in target_slots:
			if slot.is_empty():
				return slot.place_value_from_deck(card)
		var new_idx := add_slot(is_dealer)
		return target_slots[new_idx].place_value_from_deck(card)

	func place_power_on_slot(power: PowerCard, slot_i: int, is_dealer: bool = false) -> bool:
		var target_slots := _get_side_slots(is_dealer)
		if slot_i < 0 or slot_i >= target_slots.size():
			push_error("Invalid slot index: %d" % slot_i)
			return false
		return target_slots[slot_i].place_power(power)

	func pickup_power_from_slot(slot_i: int, power_i: int, is_dealer: bool = false) -> PowerCard:
		var target_slots := _get_side_slots(is_dealer)
		if slot_i < 0 or slot_i >= target_slots.size():
			push_error("Invalid slot index: %d" % slot_i)
			return null
		return target_slots[slot_i].pickup_power(power_i)

	func place_table_card(table_card: TableCard) -> void:
		if table_card != null:
			table_cards.append(table_card)

	func get_target_value() -> int:
		var target: int = BASE_TARGET
		for t_card in table_cards:
			target = t_card.modify_target(target)
		return target

	func get_side_total(is_dealer: bool = false) -> int:
		var target_slots := _get_side_slots(is_dealer)
		var aces: int = 0
		var non_ace_sum: int = 0

		for slot in target_slots:
			if slot.is_empty():
				continue
			if slot.value_card.rank == ValueCard.Rank.ACE and slot.power_cards.is_empty():
				aces += 1
			else:
				non_ace_sum += slot.get_effective_value(true)

		var total: int = non_ace_sum + (aces * 11)
		var target: int = get_target_value()
		while total > target and aces > 0:
			total -= 10
			aces -= 1
		return total

	func is_bust(is_dealer: bool = false) -> bool:
		return get_side_total(is_dealer) > get_target_value()

	func clear_round() -> void:
		slots.clear()
		dealer_slots.clear()
		table_cards.clear()
		slots.append(CardSlot.new())
		dealer_slots.append(CardSlot.new())


class Hand extends RefCounted:
	var cards: Array[Card] = []
	var table: Table

	func _init(c_table: Table, c_cards: Array[Card] = []) -> void:
		table = c_table
		cards = c_cards.duplicate()

	func play_table(hand_i: int) -> bool:
		if hand_i < 0 or hand_i >= cards.size():
			push_error("Invalid hand index: %d" % hand_i)
			return false
		if cards[hand_i] is not TableCard:
			return false

		var table_card: TableCard = cards[hand_i]
		table.place_table_card(table_card)
		cards.remove_at(hand_i)
		return true

	func play_power(hand_i: int, slot_i: int, is_dealer: bool = false) -> bool:
		if hand_i < 0 or hand_i >= cards.size():
			push_error("Invalid hand index: %d" % hand_i)
			return false
		if cards[hand_i] is not PowerCard:
			return false

		var power: PowerCard = cards[hand_i]
		if not table.place_power_on_slot(power, slot_i, is_dealer):
			return false

		cards.remove_at(hand_i)
		return true

	func take_power_from_table(slot_i: int, power_i: int, is_dealer: bool = false) -> bool:
		var power: PowerCard = table.pickup_power_from_slot(slot_i, power_i, is_dealer)
		if power == null:
			return false
		cards.append(power)
		return true
