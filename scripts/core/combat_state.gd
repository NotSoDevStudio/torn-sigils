class_name CombatState
extends RefCounted
## Pure headless-testable state machine for Torn Sigils battles.
## Handles Ink, Clarity/Dread, Ward, Bleed (player & enemy!), Exposed, Might, Wear & Tear piles, and Boss Phase 2.

signal state_changed
signal log_event(event: Dictionary)
signal lore_unlocked(lore_id: String)
signal card_discovered(card_id: String)

const HAND_SIZE: int = 5
const BASE_INK: int = 3

var player_hp: int = 44
var player_max_hp: int = 44
var player_clarity: int = 10
var player_max_clarity: int = 10
var player_ward: int = 0
var player_might: int = 0
var player_bleed: int = 0
var player_ink: int = BASE_INK
var player_max_ink: int = BASE_INK

var deck_master: Array[Dictionary] = []
var draw_pile: Array[Dictionary] = []
var hand: Array[Dictionary] = []
var discard_pile: Array[Dictionary] = []
var shredded_level: Array[Dictionary] = []
var ash_stage: Array[Dictionary] = []

var enemies: Array[Dictionary] = []
var current_level_index: int = 0
var turn_number: int = 1
var cards_torn_this_run: int = 0
var total_damage_dealt: int = 0
var _uid_counter: int = 1
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	_rng.randomize()


func start_new_run() -> void:
	player_max_hp = 44
	player_hp = 44
	player_max_clarity = 10
	player_clarity = 10
	player_ward = 0
	player_might = 0
	player_bleed = 0
	player_max_ink = BASE_INK
	player_ink = BASE_INK
	cards_torn_this_run = 0
	total_damage_dealt = 0
	current_level_index = 0
	ash_stage.clear()
	deck_master.clear()
	for card_id in GameDatabase.get_starter_deck():
		add_card_to_master(card_id)


func apply_intro_bonus(bonus: Dictionary) -> void:
	if bonus.has("max_clarity"):
		var delta: int = int(bonus["max_clarity"])
		player_max_clarity += delta
		player_clarity += delta
	if bonus.has("add_card"):
		add_card_to_master(str(bonus["add_card"]))
	if bonus.has("lore"):
		lore_unlocked.emit(str(bonus["lore"]))


func add_card_to_master(card_id: String) -> Dictionary:
	var card: Dictionary = GameDatabase.get_card(card_id)
	card["uid"] = _uid_counter
	_uid_counter += 1
	deck_master.append(card)
	card_discovered.emit(card_id)
	return card


func apply_camp_choice(choice: Dictionary) -> void:
	if choice.has("max_hp"):
		var mh: int = int(choice["max_hp"])
		player_max_hp += mh
		player_hp += mh
	if choice.has("max_clarity"):
		var mc: int = int(choice["max_clarity"])
		player_max_clarity += mc
	if choice.has("heal"):
		player_hp = mini(player_max_hp, player_hp + int(choice["heal"]))
	if choice.has("clarity"):
		player_clarity = mini(player_max_clarity, player_clarity + int(choice["clarity"]))
	if choice.has("card_id"):
		add_card_to_master(str(choice["card_id"]))
	if choice.has("extra_card"):
		add_card_to_master(str(choice["extra_card"]))
	if choice.has("stitch_stage"):
		stitch_stage_cards(int(choice["stitch_stage"]))
	if choice.has("lore"):
		lore_unlocked.emit(str(choice["lore"]))


func stitch_stage_cards(count: int) -> int:
	var stitched: int = 0
	while stitched < count and not ash_stage.is_empty():
		ash_stage.pop_back()
		stitched += 1
	return stitched


func start_level(level_idx: int) -> void:
	current_level_index = level_idx
	turn_number = 1
	player_ward = 0
	player_might = 0
	player_bleed = 0
	player_ink = player_max_ink
	shredded_level.clear()
	discard_pile.clear()
	hand.clear()
	draw_pile.clear()

	var ash_uids: Dictionary = {}
	for ac in ash_stage:
		ash_uids[int(ac["uid"])] = true
	for mc in deck_master:
		if not ash_uids.has(int(mc["uid"])):
			draw_pile.append(mc.duplicate(true))
	_shuffle(draw_pile)

	enemies.clear()
	var lvl: Dictionary = GameDatabase.get_level(level_idx)
	var enemy_ids: Array = lvl["enemies"]
	for i in range(enemy_ids.size()):
		var ed: Dictionary = GameDatabase.get_enemy(str(enemy_ids[i]))
		ed["slot"] = i
		ed["hp"] = int(ed["max_hp"])
		ed["ward"] = 0
		ed["bleed"] = 0
		ed["exposed"] = 0
		ed["might"] = 0
		ed["phase"] = 1
		ed["intent_idx"] = 0
		ed["alive"] = true
		ed["intent"] = _pick_intent(ed)
		enemies.append(ed)

	draw_cards(HAND_SIZE)
	state_changed.emit()


func _shuffle(arr: Array[Dictionary]) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j: int = _rng.randi_range(0, i)
		var tmp: Dictionary = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp


func draw_cards(count: int) -> int:
	var drawn: int = 0
	for _i in range(count):
		if hand.size() >= 7:
			break
		if draw_pile.is_empty():
			if discard_pile.is_empty():
				break
			draw_pile.append_array(discard_pile)
			discard_pile.clear()
			_shuffle(draw_pile)
		var card: Dictionary = draw_pile.pop_back()
		hand.append(card)
		drawn += 1
	return drawn


func is_player_frayed() -> bool:
	return player_clarity <= 0


func living_enemy_indices() -> Array[int]:
	var out: Array[int] = []
	for i in range(enemies.size()):
		if bool(enemies[i]["alive"]):
			out.append(i)
	return out


func can_play_card(hand_idx: int) -> bool:
	if hand_idx < 0 or hand_idx >= hand.size():
		return false
	return player_ink >= int(hand[hand_idx]["cost"])


func play_card(hand_idx: int, target_idx: int = -1) -> Dictionary:
	if not can_play_card(hand_idx):
		return {"ok": false, "reason": "not_enough_ink"}

	var card: Dictionary = hand[hand_idx]
	var cost: int = int(card["cost"])
	var target_mode: String = str(card.get("target", "SELF"))

	if target_mode == "ENEMY":
		var living: Array[int] = living_enemy_indices()
		if living.is_empty():
			return {"ok": false, "reason": "no_enemies"}
		if target_idx < 0 or target_idx >= enemies.size() or not bool(enemies[target_idx]["alive"]):
			target_idx = living[0]

	player_ink -= cost
	hand.remove_at(hand_idx)

	var result: Dictionary = {
		"ok": true,
		"card": card.duplicate(true),
		"target_idx": target_idx,
		"events": [],
		"phase2_triggered": false,
		"torn_tier": str(card.get("wear", "LEVEL"))
	}

	if card.has("ward"):
		var w: int = int(card["ward"])
		player_ward += w
		result["events"].append({"type": "player_ward", "amount": w})
	if card.has("heal"):
		var h: int = int(card["heal"])
		player_hp = mini(player_max_hp, player_hp + h)
		result["events"].append({"type": "player_heal", "amount": h})
	if bool(card.get("cleanse_bleed", false)) and player_bleed > 0:
		var cured: int = player_bleed
		player_bleed = 0
		result["events"].append({"type": "player_cure_bleed", "amount": cured})
	if card.has("clarity"):
		var cl: int = int(card["clarity"])
		player_clarity = mini(player_max_clarity, player_clarity + cl)
		result["events"].append({"type": "player_clarity", "amount": cl})
	if card.has("might"):
		var mi: int = int(card["might"])
		player_might += mi
		result["events"].append({"type": "player_might", "amount": mi})
	if card.has("ink_gain"):
		var ig: int = int(card["ink_gain"])
		player_ink += ig
		result["events"].append({"type": "player_ink", "amount": ig})

	var targets: Array[int] = []
	if target_mode == "ENEMY" and target_idx >= 0:
		targets.append(target_idx)
	elif target_mode == "ALL_ENEMIES":
		targets = living_enemy_indices()

	var base_dmg: int = int(card.get("damage", 0))
	var hits: int = int(card.get("hits", 1))
	var used_might: bool = false
	for ti in targets:
		if base_dmg > 0:
			for _h in range(hits):
				if not bool(enemies[ti]["alive"]):
					break
				var raw: int = base_dmg + player_might
				if player_might > 0:
					used_might = true
				var dealt_info: Dictionary = _damage_enemy(ti, raw)
				result["events"].append(dealt_info)
				if bool(dealt_info.get("phase2", false)):
					result["phase2_triggered"] = true
					result["phase2_line"] = str(enemies[ti].get("phase2_line", ""))
		if card.has("bleed") and bool(enemies[ti]["alive"]):
			var bl: int = int(card["bleed"])
			enemies[ti]["bleed"] = int(enemies[ti]["bleed"]) + bl
			result["events"].append({"type": "enemy_status", "idx": ti, "status": "BLEED", "amount": bl})
		if card.has("exposed") and bool(enemies[ti]["alive"]):
			var ex: int = int(card["exposed"])
			enemies[ti]["exposed"] = int(enemies[ti]["exposed"]) + ex
			result["events"].append({"type": "enemy_status", "idx": ti, "status": "EXPOSED", "amount": ex})

	if used_might:
		player_might = 0

	if card.has("mend_level"):
		var mend_n: int = int(card["mend_level"])
		for _m in range(mend_n):
			if not shredded_level.is_empty():
				var restored: Dictionary = shredded_level.pop_back()
				if hand.size() < 7:
					hand.append(restored)
				else:
					draw_pile.append(restored)
				result["events"].append({"type": "mended", "card_name": str(restored["name"])})

	if card.has("draw"):
		draw_cards(int(card["draw"]))

	var wear: String = str(card.get("wear", "LEVEL"))
	match wear:
		"REUSABLE":
			discard_pile.append(card)
		"STAGE":
			ash_stage.append(card)
			cards_torn_this_run += 1
		_:
			shredded_level.append(card)
			cards_torn_this_run += 1

	if hand.is_empty() and draw_pile.is_empty() and discard_pile.is_empty():
		var emergency: Dictionary = GameDatabase.get_card("scrap_scratch")
		emergency["uid"] = _uid_counter
		_uid_counter += 1
		hand.append(emergency)

	log_event.emit(result)
	state_changed.emit()
	return result


func _damage_enemy(idx: int, raw_amount: int) -> Dictionary:
	var e: Dictionary = enemies[idx]
	var dmg: int = raw_amount
	if int(e["exposed"]) > 0:
		dmg = int(ceil(float(dmg) * 1.5))
	var blocked: int = mini(int(e["ward"]), dmg)
	e["ward"] = int(e["ward"]) - blocked
	var hp_loss: int = maxi(0, dmg - blocked)
	e["hp"] = maxi(0, int(e["hp"]) - hp_loss)
	total_damage_dealt += hp_loss

	var triggered_p2: bool = false
	if bool(e.get("is_boss", false)) and int(e.get("phase", 1)) == 1 and int(e["hp"]) > 0 and int(e["hp"]) <= int(e["max_hp"]) / 2:
		e["phase"] = 2
		e["name"] = str(e.get("phase2_name", e["name"]))
		e["subtitle"] = str(e.get("phase2_subtitle", e["subtitle"]))
		e["texture"] = str(e.get("phase2_texture", e["texture"]))
		e["ward"] = int(e["ward"]) + 12
		e["bleed"] = 0
		e["exposed"] = 0
		e["intent_idx"] = 0
		e["intent"] = _pick_intent(e)
		triggered_p2 = true

	var died: bool = false
	if int(e["hp"]) <= 0:
		e["alive"] = false
		died = true

	return {
		"type": "enemy_hit",
		"idx": idx,
		"name": str(e["name"]),
		"damage": hp_loss,
		"blocked": blocked,
		"died": died,
		"phase2": triggered_p2
	}


func end_turn() -> Array[Dictionary]:
	var actions: Array[Dictionary] = []

	while not hand.is_empty():
		discard_pile.append(hand.pop_back())

	# Player Bleed tick before enemy acts
	if player_bleed > 0 and player_hp > 0:
		var pb: int = player_bleed
		player_hp = maxi(0, player_hp - pb)
		player_bleed = maxi(0, pb - 1)
		actions.append({"type": "player_bleed_tick", "idx": -1, "damage": pb})

	for i in range(enemies.size()):
		var e: Dictionary = enemies[i]
		if not bool(e["alive"]) or player_hp <= 0:
			continue
		if int(e["bleed"]) > 0:
			var bl: int = int(e["bleed"])
			var b_res: Dictionary = _damage_enemy(i, bl)
			b_res["source"] = "BLEED"
			if bool(b_res.get("phase2", false)):
				b_res["phase2_line"] = str(e.get("phase2_line", ""))
			actions.append(b_res)
			e["bleed"] = maxi(0, bl - 1)
			if not bool(e["alive"]):
				continue

		var intent: Dictionary = e["intent"]
		var itype: String = str(intent.get("type", "ATTACK"))
		if intent.has("ward"):
			var ew: int = int(intent["ward"])
			e["ward"] = int(e["ward"]) + ew
			actions.append({"type": "enemy_ward", "idx": i, "name": str(e["name"]), "amount": ew})
		if intent.has("might"):
			var em: int = int(intent["might"])
			e["might"] = int(e["might"]) + em
			actions.append({"type": "enemy_might", "idx": i, "name": str(e["name"]), "amount": em})
		if intent.has("value") and int(intent["value"]) > 0:
			var hits: int = int(intent.get("hits", 1))
			for _h in range(hits):
				if player_hp <= 0:
					break
				var raw_atk: int = int(intent["value"]) + int(e["might"])
				if is_player_frayed():
					raw_atk = int(ceil(float(raw_atk) * 1.3))
				var blocked: int = mini(player_ward, raw_atk)
				player_ward -= blocked
				var hp_loss: int = maxi(0, raw_atk - blocked)
				player_hp = maxi(0, player_hp - hp_loss)
				actions.append({
					"type": "player_hit",
					"idx": i,
					"name": str(e["name"]),
					"damage": hp_loss,
					"blocked": blocked,
					"itype": itype
				})
		if intent.has("bleed") and player_hp > 0:
			var pbl: int = int(intent["bleed"])
			player_bleed += pbl
			actions.append({"type": "player_bleed_add", "idx": i, "name": str(e["name"]), "amount": pbl})
		if intent.has("dread") and player_hp > 0:
			var dr: int = int(intent["dread"])
			player_clarity = maxi(0, player_clarity - dr)
			actions.append({"type": "player_dread", "idx": i, "name": str(e["name"]), "amount": dr})

		if int(e["exposed"]) > 0:
			e["exposed"] = maxi(0, int(e["exposed"]) - 1)
		e["intent_idx"] = int(e["intent_idx"]) + 1
		e["intent"] = _pick_intent(e)

	if player_hp > 0 and not living_enemy_indices().is_empty():
		turn_number += 1
		player_ward = 0
		player_ink = player_max_ink
		draw_cards(HAND_SIZE)

	state_changed.emit()
	return actions


func _pick_intent(enemy: Dictionary) -> Dictionary:
	var list: Array = enemy.get("intents", [])
	if int(enemy.get("phase", 1)) == 2 and enemy.has("phase2_intents"):
		list = enemy["phase2_intents"]
	if list.is_empty():
		return {"type": "ATTACK", "label": "Strike", "value": 6, "hits": 1}
	return list[int(enemy.get("intent_idx", 0)) % list.size()].duplicate(true)


func is_battle_won() -> bool:
	return living_enemy_indices().is_empty() and player_hp > 0


func is_battle_lost() -> bool:
	return player_hp <= 0
