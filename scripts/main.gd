extends Control
## Root scene router managing Title -> VN Intro -> Stage I Battles/Camp Choices -> Epilogue -> Result.
## Handles Android safe areas, hardware Back button, and pause auto-save.

var _screen_host: Control
var _modal_layer: Control
var _active_modal: Control = null
var _state: CombatState
var _current_screen_name: String = "TITLE"


func _ready() -> void:
	_state = CombatState.new()
	_state.lore_unlocked.connect(SaveManager.unlock_lore)
	_state.card_discovered.connect(SaveManager.discover_card)
	_screen_host = Control.new()
	_screen_host.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_screen_host)

	_modal_layer = Control.new()
	_modal_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_modal_layer.z_index = 110
	add_child(_modal_layer)

	_apply_safe_area()
	get_viewport().size_changed.connect(_apply_safe_area)
	show_title()


func _apply_safe_area() -> void:
	if not OS.has_feature("android") and not OS.has_feature("ios"):
		return
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	var win: Vector2i = DisplayServer.window_get_size()
	if win.x <= 0 or win.y <= 0:
		return
	var sx: float = 1280.0 / float(win.x)
	var sy: float = 720.0 / float(win.y)
	_screen_host.offset_left = float(safe.position.x) * sx * 0.5
	_screen_host.offset_right = -float(win.x - (safe.position.x + safe.size.x)) * sx * 0.5


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		SaveManager.save_data()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if is_instance_valid(_active_modal):
			_active_modal.queue_free()
			_active_modal = null
		elif _current_screen_name != "TITLE":
			show_title()
		else:
			get_tree().quit()


func _clear_screen() -> void:
	AudioManager.stop_voice()
	for ch in _screen_host.get_children():
		ch.queue_free()
	if is_instance_valid(_active_modal):
		_active_modal.queue_free()
		_active_modal = null


func _open_modal(modal: Control) -> void:
	if is_instance_valid(_active_modal):
		_active_modal.queue_free()
	_active_modal = modal
	_modal_layer.add_child(modal)


func show_title() -> void:
	_clear_screen()
	_current_screen_name = "TITLE"
	var t := TitleScreen.new()
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t.play_pressed.connect(_start_run)
	t.codex_pressed.connect(_open_codex)
	t.guide_pressed.connect(_open_guide)
	_screen_host.add_child(t)


func _start_run(start_stage: int = 1) -> void:
	SaveManager.record_run_start()
	_state.start_new_run()
	if start_stage == 2:
		# Tuned kit for jumping directly into Stage II
		_state.player_max_hp = 52
		_state.player_hp = 52
		_state.add_card_to_master("crimson_slash")
		_state.add_card_to_master("folded_bastion")
		_state.add_card_to_master("binding_salve")
		_start_level(4)
		return
	elif start_stage == 3:
		# Tuned kit for jumping directly into Stage III
		_state.player_max_hp = 58
		_state.player_hp = 58
		_state.player_max_clarity = 14
		_state.player_clarity = 14
		_state.add_card_to_master("margin_rend")
		_state.add_card_to_master("needle_volley")
		_state.add_card_to_master("folded_bastion")
		_state.add_card_to_master("binding_salve")
		_state.add_card_to_master("first_authors_oath")
		_start_level(7)
		return
	_show_vn("intro", func(bonus: Dictionary) -> void:
		_state.apply_intro_bonus(bonus)
		_start_level(0)
	)


func _show_vn(scene_id: String, on_done: Callable) -> void:
	_clear_screen()
	_current_screen_name = "VN"
	var vn := VNScreen.new()
	vn.setup(scene_id)
	vn.scene_finished.connect(on_done)
	_screen_host.add_child(vn)


func _start_level(idx: int) -> void:
	_clear_screen()
	_current_screen_name = "BATTLE"
	_state.start_level(idx)
	var stage_num: int = int(GameDatabase.get_level(idx).get("stage", 1))
	if stage_num > int(SaveManager.data.get("highest_stage", 1)):
		SaveManager.data["highest_stage"] = stage_num
		SaveManager.save_data()
	var b := BattleScreen.new()
	b.setup(_state)
	b.codex_requested.connect(_open_codex)
	b.guide_requested.connect(_open_guide)
	b.menu_requested.connect(show_title)
	b.modal_opened.connect(_open_modal)
	b.battle_won.connect(func() -> void:
		var lvl: Dictionary = GameDatabase.get_level(idx)
		var post_vn: String = str(lvl.get("post_vn", ""))
		var camp: Array = lvl.get("camp_choices", [])
		if idx >= GameDatabase.LEVELS.size() - 1:
			SaveManager.record_win()
			SaveManager.unlock_lore("elder_oath")
			SaveManager.unlock_lore("final_truth")
			_show_vn("epilogue", func(_b: Dictionary) -> void:
				_show_result(true)
			)
		elif not camp.is_empty():
			_show_camp(camp, post_vn, idx + 1)
		elif post_vn != "":
			_show_vn(post_vn, func(_b: Dictionary) -> void:
				_start_level(idx + 1)
			)
		else:
			_start_level(idx + 1)
	)
	b.battle_lost.connect(func() -> void:
		_show_result(false)
	)
	_screen_host.add_child(b)
	# Auto-open Field Guide once on the very first battle so Ward/Might/Clarity are crystal clear!
	if idx == 0 and not bool(SaveManager.data.get("tutorial_seen", false)):
		_open_guide()


func _show_camp(choices: Array, next_vn: String, next_level_idx: int) -> void:
	_clear_screen()
	_current_screen_name = "CAMP"
	var c := CampChoiceScreen.new()
	c.setup(_state, choices)
	c.choice_picked.connect(func(ch: Dictionary) -> void:
		_state.apply_camp_choice(ch)
		if next_vn != "":
			_show_vn(next_vn, func(_b: Dictionary) -> void:
				_start_level(next_level_idx)
			)
		else:
			_start_level(next_level_idx)
	)
	_screen_host.add_child(c)


func _show_result(won: bool) -> void:
	_clear_screen()
	_current_screen_name = "RESULT"
	var r := ResultScreen.new()
	r.setup(won, _state)
	r.replay_pressed.connect(_start_run)
	r.title_pressed.connect(show_title)
	r.codex_pressed.connect(_open_codex)
	_screen_host.add_child(r)


func _open_codex() -> void:
	var modal := CodexModal.new()
	modal.show_codex()
	_open_modal(modal)


func _open_guide() -> void:
	var modal := GuideModal.new()
	_open_modal(modal)
