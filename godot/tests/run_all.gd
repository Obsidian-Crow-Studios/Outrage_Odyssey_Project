extends SceneTree

## Headless Episode 1 checks. No plugins.
##   godot --headless --path godot -s res://tests/run_all.gd
## Exit code is 0 when every check passes, 1 otherwise.

const MENU := "res://scenes/main_menu.tscn"
const INPUT_SECONDS := 2.0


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
	var moved := await _simulate_input(level)
	print("SMOKE input moved %.1f px over %.1f s" % [moved, INPUT_SECONDS])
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
	var start: Vector2 = level.player.global_position
	var actions: Array[String] = ["move_right", "move_down", "move_left", "move_up"]
	var t0 := Time.get_ticks_msec()
	var step := 0
	while Time.get_ticks_msec() - t0 < int(INPUT_SECONDS * 1000.0):
		var action := actions[step % actions.size()]
		Input.action_press(action)
		if step % 15 == 0:
			Input.action_press("interact")
		var key := InputEventKey.new()
		key.physical_keycode = KEY_W if step % 2 == 0 else KEY_D
		key.pressed = true
		key.echo = false
		Input.parse_input_event(key)
		await process_frame
		Input.action_release("interact")
		Input.action_release(action)
		key.pressed = false
		Input.parse_input_event(key)
		step += 1
	for action in actions:
		Input.action_release(action)
	if level.current_npc:
		level.current_npc.is_frozen = false
		level.current_npc = null
	if level.dialogue_panel:
		level.dialogue_panel.visible = false
	return level.player.global_position.distance_to(start)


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
		# Missing diner masters are tracked separately from script crashes.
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
