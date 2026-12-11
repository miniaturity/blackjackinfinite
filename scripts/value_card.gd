class_name ValueCard
extends Card

enum Suit { SPADES, HEARTS, DIAMONDS, CLUBS, NONE }
enum Rank { JOKER = 0, ACE = 1, TWO = 2, THREE = 3, FOUR = 4, FIVE = 5, SIX = 6, SEVEN = 7, EIGHT = 8, NINE = 9, TEN = 10, JACK = 11, QUEEN = 12, KING = 13 }

@export var suit: Suit = Suit.NONE
@export var rank: Rank = Rank.TWO

var attached_powers: Array[PowerCard] = []

func get_card_name() -> String:
	var rank_str: String = Rank.keys()[rank].capitalize()
	if suit == Suit.NONE or rank == Rank.JOKER:
		return rank_str
	return "%s of %s" % [rank_str, Suit.keys()[suit].capitalize()]

func get_base_value(ace_high: bool = true) -> int:
	match rank:
		Rank.JOKER:
			return 0
		Rank.ACE:
			return 11 if ace_high else 1
		Rank.JACK, Rank.QUEEN, Rank.KING:
			return 10
		_:
			return int(rank)

func get_effective_value(ace_high: bool = true) -> int:
	var value := get_base_value(ace_high)
	for power in attached_powers:
		value = power.modify_value(value, self)
	return value
