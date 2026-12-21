## IdleActs — which idle a guard stands in next (ENEMIES, 2026-12-21, Director: *"um mecanismo que selecione as diferentes poses e crie uma
## sequencia logica, ainda que randomica, tentando usar o mesmo loop depois que os demais ja tiverem sido utilizados"*).
##
## A shuffled DECK of acts: every act is dealt once before any is dealt again, and the first card of a new deck is never the last one dealt. The
## caller owns the random numbers (a guard's own, seeded from its name), so the same guard plays the same sequence in every run. The deck knows
## nothing of clips, hands or turns: the caller lists the acts it may use and what each one is.
class_name IdleActs
extends RefCounted

var _acts: PackedStringArray = []
var _deck: PackedStringArray = []
var _last: String = ""


func _init(acts: PackedStringArray) -> void:
	_acts = acts


## The next act, "" when there are none to deal.
func next(rng: RandomNumberGenerator) -> String:
	if _acts.is_empty():
		return ""
	if _deck.is_empty():
		_deck = _acts.duplicate()
		for i in range(_deck.size() - 1, 0, -1):   ## Fisher-Yates, our own rng
			var j: int = rng.randi_range(0, i)
			var held: String = _deck[i]
			_deck[i] = _deck[j]
			_deck[j] = held
		if _deck.size() > 1 and _deck[_deck.size() - 1] == _last:   ## the card dealt first is the deck's last
			var held: String = _deck[_deck.size() - 1]
			_deck[_deck.size() - 1] = _deck[0]
			_deck[0] = held
	_last = _deck[_deck.size() - 1]
	_deck.remove_at(_deck.size() - 1)
	return _last
