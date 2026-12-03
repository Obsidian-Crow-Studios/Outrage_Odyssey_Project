extends SceneTree

## Headless Episode 1 checks. No plugins.
##   godot --headless --path godot -s res://tests/run_all.gd
## Exit code is 0 when every check passes, 1 otherwise.

const MENU := "res://scenes/main_menu.tscn"
## Open floor cell (gx 3, gy 7): no prop, wall, or cast station on that row.
const MOVE_CELL := Vector2i(3, 7)
## Jada walks at 180 px/s. 48px is a real step, not a one-frame nudge.
const MOVE_MIN_PX := 48.0
const MOVE_BUDGET_MS := 1000


class ErrorLog extends Logger:
	var records: Array[Dictionary] = []

	func _log_error(function: String, file: String, line: int, code: String, rationale: String, editor_notify: bool, error_type: int, script_backtraces: Array[ScriptBacktrace]) -> void:
		records.append({
			"type": error_type,
			"function": function,
			"file": file,
			"line": line,
			"code": code,
			"rationale": rationale,
		})

	func _log_message(message: String, error: bool) -> void:
		if error or message.contains("ERROR") or message.contains("WARNING") or message.contains("SCRIPT"):
			records.append({
				"type": -1,
				"function": "",
				"file": "",
				"line": 0,
				"code": "",
				"rationale": message,
			})


var _log := ErrorLog.new()
var _passed: Array[String] = []
var _failed: Array[String] = []


func _initialize() -> void:
	OS.add_logger(_log)
	var code := await _run()
	_print_log()
	if current_scene:
		current_scene.free()
	print("RESULTS pass=%d fail=%d" % [_passed.size(), _failed.size()])
	for name in _passed:
		print("PASS %s" % name)
	for name in _failed:
		print("FAIL %s" % name)
	quit(1 if _failed.size() > 0 or code != OK else OK)


func _run() -> int:
	var menu_err := change_scene_to_file(MENU)
	if menu_err != OK:
		_fail("test_scenes_load", "main menu change_scene err %s" % menu_err)
		return menu_err
	for _i in 4:
		await process_frame
	var menu := current_scene
	if menu == null or not menu.has_method("_on_start_pressed"):
		_fail("test_scenes_load", "main menu did not load")
		return ERR_CANT_CREATE
	var start: Button = menu.get_node_or_null("Start") as Button
	if start == null or start.text.find("Diner") < 0:
		_fail("test_scenes_load", "Start — Diner button missing")
		return ERR_CANT_CREATE
	# Same path as a click on Start.
	start.pressed.emit()
	var level = null
	for _i in 20:
		await process_frame
		var scene = current_scene
		if scene and scene.get("player") != null and scene.get("heat_label") != null:
			level = scene
			break
	if level == null:
		_fail("test_scenes_load", "diner did not load from the main menu")
		return ERR_CANT_CREATE
	_check_audio()
	var moved := await _simulate_input(level)
	print("SMOKE input moved %.1f px (minimum %.1f) from cell %s" % [moved, MOVE_MIN_PX, MOVE_CELL])
	if level.player == null or moved < MOVE_MIN_PX:
		_fail("test_player_moves", "player moved %.1f px from %s; need >= %.1f along an open path" % [moved, MOVE_CELL, MOVE_MIN_PX])
	else:
		_pass("test_player_moves")
	var script_errors := _script_errors()
	var export_warnings := _matching("will not work on export")
	if script_errors.is_empty() and export_warnings.is_empty():
		_pass("test_scenes_load")
	else:
		var bits: PackedStringArray = PackedStringArray()
		if not script_errors.is_empty():
			bits.append("script errors: %s" % script_errors)
		if not export_warnings.is_empty():
			bits.append("export warnings: %s" % export_warnings.size())
		_fail("test_scenes_load", " ".join(bits))

	var packed = load("res://tests/ep1_rules.gd")
	if packed == null or not (packed is GDScript) or not (packed as GDScript).can_instantiate():
		_fail("test_rules_script", "ep1_rules.gd failed to compile")
		return ERR_PARSE_ERROR
	var rules = (packed as GDScript).new()
	root.add_child(rules)
	await rules.run(self, level)
	_passed.append_array(rules.passed)
	_failed.append_array(rules.failed)
	return OK if _failed.is_empty() else ERR_BUG


func _simulate_input(level) -> float:
	var player = level.get("player")
	if player == null or not level.has_method("_cell_world"):
		return 0.0
	var home: Vector2 = player.global_position
	var cell: Vector2 = level._cell_world(MOVE_CELL.x, MOVE_CELL.y)
	player.global_position = level.world.to_global(cell)
	player.velocity = Vector2.ZERO
	player.move_target = Vector2.INF
	await process_frame
	var start: Vector2 = player.global_position
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < MOVE_BUDGET_MS:
		Input.action_press("move_right")
		await process_frame
		if player.global_position.distance_to(start) >= MOVE_MIN_PX:
			break
	Input.action_release("move_right")
	Input.action_release("move_left")
	Input.action_release("move_up")
	Input.action_release("move_down")
	var moved: float = player.global_position.distance_to(start)
	player.global_position = home
	player.velocity = Vector2.ZERO
	player.move_target = Vector2.INF
	return moved


func _check_audio() -> void:
	# GameAudio push_error text stays out of test_scenes_load (see _script_errors).
	# Required vs optional is decided here from the cue lists on this branch.
	var audio = root.get_node_or_null("GameAudio")
	if audio == null:
		_fail("test_audio_required", "GameAudio autoload missing")
		return
	var constants: Dictionary = audio.get_script().get_script_constant_map()
	var required_ids: Array = constants["DINER_REQUIRED_SFX"]
	var sfx_files: Dictionary = constants["SFX"]
	var sfx_dir := str(constants["SFX_DIR"])
	var music_dir := str(constants["MUSIC_DIR"])
	var diner_bed := str(constants["BGM_VENUE_DINER"])
	var title_bed := str(constants["BGM_TITLE"])
	var venue_beds: Dictionary = constants["VENUE_BEDS"]
	var extra_beds: Array = constants["EXTRA_BEDS"]
	var players: Dictionary = audio._sfx
	var loops: Dictionary = audio._loop_cache
	var missing_required: PackedStringArray = PackedStringArray()
	for id in required_ids:
		var path: String = sfx_dir + str(sfx_files[id])
		var player = players.get(id)
		if player == null or player.stream == null:
			missing_required.append(path)
			print("AUDIO REQUIRED missing %s" % path)
		else:
			print("AUDIO REQUIRED ok %s" % path)
	for stem in [diner_bed, title_bed]:
		var path: String = music_dir + stem + ".wav"
		if loops.get(stem) == null:
			missing_required.append(path)
			print("AUDIO REQUIRED missing %s" % path)
		else:
			print("AUDIO REQUIRED ok %s" % path)
	if missing_required.is_empty():
		_pass("test_audio_required")
	else:
		_fail("test_audio_required", "missing required: %s" % ", ".join(missing_required))
	var missing_optional: PackedStringArray = PackedStringArray()
	for episode in venue_beds.keys():
		var stem := str(venue_beds[episode])
		if stem == diner_bed:
			continue
		var path: String = music_dir + stem + ".wav"
		if loops.get(stem) == null:
			missing_optional.append(path)
			print("AUDIO OPTIONAL missing %s" % path)
		else:
			print("AUDIO OPTIONAL ok %s" % path)
	for stem in extra_beds:
		var id := str(stem)
		if id == title_bed or id == diner_bed:
			continue
		var path: String = music_dir + id + ".wav"
		if loops.get(id) == null:
			missing_optional.append(path)
			print("AUDIO OPTIONAL missing %s" % path)
		else:
			print("AUDIO OPTIONAL ok %s" % path)
	print("AUDIO OPTIONAL missing count %d (allowed)" % missing_optional.size())
	_pass("test_audio_optional")


func _script_errors() -> Array[String]:
	var out: Array[String] = []
	for rec in _log.records:
		var rationale := str(rec["rationale"])
		var code := str(rec["code"])
		var text := rationale + " " + code
		var kind := int(rec["type"])
		var is_script := kind == 2 or text.contains("SCRIPT ERROR") or text.contains("Parse Error")
		is_script = is_script or text.contains("Invalid call") or text.contains("Nonexistent function")
		if not is_script:
			continue
		# GameAudio push_error lines name a cue and a .wav path. Those are
		# classified by test_audio_required / AUDIO OPTIONAL, not as script crashes.
		# A missing required master still fails the suite in _check_audio.
		if text.contains("GameAudio:") or text.contains(".wav"):
			continue
		out.append("%s:%s %s" % [rec["file"], rec["line"], text.strip_edges()])
	return out


func _matching(fragment: String) -> Array[String]:
	var out: Array[String] = []
	for rec in _log.records:
		var text := "%s %s" % [rec["code"], rec["rationale"]]
		if text.contains(fragment):
			out.append(text.strip_edges())
	return out


func _print_log() -> void:
	print("SMOKE_LOG begin")
	var seen := {}
	for rec in _log.records:
		var line := "%s:%s %s %s" % [rec["file"], rec["line"], rec["code"], rec["rationale"]]
		if seen.has(line):
			continue
		seen[line] = true
		var kind := int(rec["type"])
		var label := "other"
		if kind == 0:
			label = "error"
		elif kind == 1:
			label = "warning"
		elif kind == 2:
			label = "script"
		elif kind == 3:
			label = "shader"
		print("SMOKE %s %s" % [label, line])
	print("SMOKE_LOG end (%d unique)" % seen.size())


func _pass(name: String) -> void:
	_passed.append(name)
	print("PASS %s" % name)


func _fail(name: String, detail: String) -> void:
	_failed.append("%s — %s" % [name, detail])
	print("FAIL %s — %s" % [name, detail])
