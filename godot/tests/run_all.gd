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
## Later-episode beds. A missing-file notice that names only one of these is
## allowed. Every other .wav / GameAudio line fails the suite.
var _optional_bed_stems: PackedStringArray = PackedStringArray()


func _initialize() -> void:
	OS.add_logger(_log)
	var code := await _run()
	# Drop AudioStreamPlaybackWAV before the audio server shuts down.
	var audio = root.get_node_or_null("GameAudio")
	if audio and audio.has_method("finish_shutdown"):
		await audio.finish_shutdown()
	elif audio and audio.has_method("shutdown"):
		audio.shutdown()
	if current_scene:
		current_scene.free()
	await process_frame
	_print_log()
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
	var wav_problems := _unexpected_wav_log()
	if script_errors.is_empty() and export_warnings.is_empty() and wav_problems.is_empty():
		_pass("test_scenes_load")
	else:
		var bits: PackedStringArray = PackedStringArray()
		if not script_errors.is_empty():
			bits.append("script errors: %s" % script_errors)
		if not export_warnings.is_empty():
			bits.append("export warnings: %s" % export_warnings.size())
		if not wav_problems.is_empty():
			bits.append("wav errors: %s" % wav_problems)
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
	await _run_snes_checks()
	await _check_audio_shutdown()
	return OK if _failed.is_empty() else ERR_BUG


func _run_snes_checks() -> void:
	var packed = load("res://tests/audio_snes_check.gd")
	if packed == null or not (packed is GDScript) or not (packed as GDScript).can_instantiate():
		_fail("test_snes_script", "audio_snes_check.gd failed to compile")
		return
	var check = (packed as GDScript).new()
	root.add_child(check)
	await check.run(self)
	_passed.append_array(check.passed)
	_failed.append_array(check.failed)
	check.queue_free()
	# Shutdown requires a bed that is still playing. Win/lose stop it on purpose.
	var audio = root.get_node_or_null("GameAudio")
	if audio and audio.has_method("play_bgm") and (audio.music == null or not audio.music.playing):
		audio.play_bgm("bgm_venue_01_diner")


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
	# Required vs optional is decided here from the cue lists on this branch.
	# Log lines are not blanket-skipped; see _is_optional_bed_missing_notice.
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
	_optional_bed_stems = PackedStringArray()
	for episode in venue_beds.keys():
		var bed := str(venue_beds[episode])
		if bed != diner_bed and bed != title_bed:
			_optional_bed_stems.append(bed)
	for extra in extra_beds:
		var bed := str(extra)
		if bed != diner_bed and bed != title_bed and not _optional_bed_stems.has(bed):
			_optional_bed_stems.append(bed)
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
	_check_audio_playback(audio, required_ids, diner_bed, title_bed)
	_check_audio_warn_once(audio, diner_bed)
	_self_check_wav_filter()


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
		out.append("%s:%s %s" % [rec["file"], rec["line"], text.strip_edges()])
	return out


func _unexpected_wav_log() -> Array[String]:
	# Anything that names a .wav or GameAudio fails, except a missing-file
	# notice for a known optional later-episode bed.
	var out: Array[String] = []
	var seen := {}
	for rec in _log.records:
		var text := ("%s %s" % [rec["code"], rec["rationale"]]).strip_edges()
		if not text.contains(".wav") and not text.contains("GameAudio:"):
			continue
		if _is_optional_bed_missing_notice(rec):
			continue
		if seen.has(text):
			continue
		seen[text] = true
		out.append(text)
	return out


func _check_audio_playback(audio, required_ids: Array, diner_bed: String, title_bed: String) -> void:
	var bad: PackedStringArray = PackedStringArray()
	for id in required_ids:
		var player: AudioStreamPlayer = audio._sfx.get(id) as AudioStreamPlayer
		if not _cue_ready(player, false):
			bad.append("sfx %s not loaded" % id)
			continue
		if str(id) == "heat_tick":
			audio.heat_tick()
		else:
			audio.play(str(id))
		if not player.playing:
			bad.append("sfx %s not playing" % id)
	# Title, then back to the diner bed so the rest of the suite keeps the venue loop.
	audio.play_bgm(title_bed)
	if not _bed_playing(audio, title_bed):
		bad.append("title bed not playing")
	audio.play_bgm(diner_bed)
	if not _bed_playing(audio, diner_bed):
		bad.append("diner bed not playing")
	if bad.is_empty():
		_pass("test_audio_playback")
	else:
		_fail("test_audio_playback", ", ".join(bad))


func _cue_ready(player: AudioStreamPlayer, looped: bool) -> bool:
	if player == null or player.stream == null or player.bus != "Master":
		return false
	var wav := player.stream as AudioStreamWAV
	if wav == null or wav.data.is_empty() or wav.mix_rate != 44100:
		return false
	if wav.format != AudioStreamWAV.FORMAT_16_BITS:
		return false
	if not is_equal_approx(wav.get_length(), _pcm_seconds(wav)):
		return false
	if looped:
		return wav.loop_mode == AudioStreamWAV.LOOP_FORWARD and wav.loop_end > wav.loop_begin
	return wav.loop_mode == AudioStreamWAV.LOOP_DISABLED


func _bed_playing(audio, stem: String) -> bool:
	var music: AudioStreamPlayer = audio.music
	if music == null or not music.playing or str(audio._music_stem) != stem:
		return false
	if not _cue_ready(music, true):
		return false
	if stem == "bgm_venue_01_diner":
		return music.stream is AudioStreamWAV and (music.stream as AudioStreamWAV).stereo
	if stem == "bgm_title":
		# The SNES title master is stereo. The placeholder chirp this check
		# was written against was mono.
		return music.stream is AudioStreamWAV and (music.stream as AudioStreamWAV).stereo
	return true


func _pcm_seconds(wav: AudioStreamWAV) -> float:
	var bytes_per_frame := 2
	if wav.format == AudioStreamWAV.FORMAT_16_BITS:
		bytes_per_frame = 4 if wav.stereo else 2
	elif wav.format == AudioStreamWAV.FORMAT_8_BITS:
		bytes_per_frame = 2 if wav.stereo else 1
	var frames := wav.data.size() / maxi(bytes_per_frame, 1)
	if wav.mix_rate <= 0:
		return 0.0
	return float(frames) / float(wav.mix_rate)


func _check_audio_warn_once(audio, diner_bed: String) -> void:
	var music: AudioStreamPlayer = audio.music
	var stream_before: AudioStream = music.stream if music else null
	var stem_before := str(audio._music_stem)
	var venue_before := str(audio.venue_stem)
	var playing_before := music != null and music.playing
	var before := _unique_mentions("bgm_venue_02_hotel")
	audio.play_venue(2)
	audio.play_venue(2)
	var after := _unique_mentions("bgm_venue_02_hotel")
	var held := (
		playing_before
		and music.playing
		and music.stream == stream_before
		and str(audio._music_stem) == stem_before
		and stem_before == diner_bed
	)
	if after == before + 1 and held:
		_pass("test_audio_warn_once")
	else:
		var playing_now := false
		if music:
			playing_now = music.playing
		_fail("test_audio_warn_once", "notices %s -> %s stem %s playing %s" % [before, after, audio._music_stem, playing_now])
	# Old play_venue_bed assigned venue_stem before play_bgm returned, so a
	# missing hotel bed replaced bgm_venue_01_diner even though nothing played.
	var venue_held := (
		venue_before == diner_bed
		and str(audio.venue_stem) == diner_bed
		and music != null
		and music.playing
		and music.stream == stream_before
		and str(audio._music_stem) == diner_bed
	)
	if venue_held:
		_pass("test_audio_venue_stem")
	else:
		_fail("test_audio_venue_stem", "venue_stem %s -> %s music_stem %s" % [venue_before, audio.venue_stem, audio._music_stem])


func _check_audio_shutdown() -> void:
	var audio = root.get_node_or_null("GameAudio")
	if audio == null or not audio.has_method("shutdown"):
		_fail("test_audio_shutdown", "shutdown missing")
		return
	var was_playing: bool = audio.music != null and audio.music.playing and audio.music.stream != null
	await audio.finish_shutdown()
	await audio.finish_shutdown()
	audio.play("heat_tick")
	audio.play_bgm("bgm_title")
	var music_cleared: bool = audio.music != null and audio.music.stream == null and not audio.music.playing
	var sfx_cleared := true
	for id in audio._sfx.keys():
		var player: AudioStreamPlayer = audio._sfx[id]
		if player == null or player.stream != null or player.playing:
			sfx_cleared = false
	var caches: bool = audio._stream_cache.is_empty() and audio._loop_cache.is_empty()
	if was_playing and music_cleared and sfx_cleared and caches:
		_pass("test_audio_shutdown")
	else:
		_fail("test_audio_shutdown", "was_playing %s music %s sfx %s caches %s" % [was_playing, music_cleared, sfx_cleared, caches])


func _unique_mentions(fragment: String) -> int:
	var seen := {}
	var count := 0
	for rec in _log.records:
		var text := ("%s %s" % [rec["code"], rec["rationale"]]).strip_edges()
		if not text.contains(fragment) or seen.has(text):
			continue
		seen[text] = true
		count += 1
	return count


func _self_check_wav_filter() -> void:
	var saved: Array[Dictionary] = _log.records.duplicate()
	_log.records = [{
		"type": 0,
		"code": "GameAudio: diner BGM master did not load: res://assets/music/bgm_venue_01_diner.wav. Silent no-op is not allowed.",
		"rationale": "",
		"file": "",
		"line": 0,
	}]
	var required_fails: bool = not _unexpected_wav_log().is_empty()
	_log.records = [{
		"type": 1,
		"code": "missing optional bed res://assets/music/bgm_venue_02_hotel.wav",
		"rationale": "",
		"file": "",
		"line": 0,
	}, {
		"type": 1,
		"code": "GameAudio: missing res://assets/music/bgm_venue_02_hotel.wav (no file; staying silent)",
		"rationale": "",
		"file": "",
		"line": 0,
	}]
	var optional_ignored: bool = _unexpected_wav_log().is_empty()
	_log.records = [{
		"type": 2,
		"code": "SCRIPT ERROR parser failed on res://assets/music/bgm_venue_02_hotel.wav",
		"rationale": "",
		"file": "res://tests/run_all.gd",
		"line": 1,
	}]
	var script_not_ignored: bool = not _script_errors().is_empty() and not _unexpected_wav_log().is_empty()
	_log.records = [{
		"type": 0,
		"code": "Failed loading resource: res://assets/sfx/sfx_heat_tick.wav.",
		"rationale": "",
		"file": "",
		"line": 0,
	}]
	var other_wav_fails: bool = not _unexpected_wav_log().is_empty()
	_log.records = saved
	var ok := required_fails and optional_ignored and script_not_ignored and other_wav_fails
	if ok:
		_pass("test_wav_filter")
	else:
		_fail("test_wav_filter", "required %s optional %s script %s other %s" % [required_fails, optional_ignored, script_not_ignored, other_wav_fails])


func _is_optional_bed_missing_notice(rec: Dictionary) -> bool:
	# Script errors are never optional, even if they mention a later-episode bed.
	if int(rec["type"]) == 2:
		return false
	var text := ("%s %s" % [rec["code"], rec["rationale"]]).strip_edges()
	if not text.to_lower().contains("missing"):
		return false
	# Required-master failures from this branch. They must still fail the suite.
	if text.contains("Silent no-op") or text.contains("refusing") or text.contains("sfx_"):
		return false
	if text.contains("bgm_venue_01_diner") or text.contains("bgm_title"):
		return false
	for stem in _optional_bed_stems:
		if not stem.is_empty() and text.contains(stem):
			return true
	return false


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
