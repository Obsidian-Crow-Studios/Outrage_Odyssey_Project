extends Node

## Extra Episode 1 checks for the SNES bed. The 34-test runner calls run().
## Live crossfade keeps the two playback heads within 50 ms. Outburst enters
## on a 132 BPM bar line and comes back after the 15 s mode.

var passed: Array[String] = []
var failed: Array[String] = []
var _case := "test_snes_adaptive"

const BAR := GameAudio.BAR_SECONDS
const POS_SLACK := 0.050

const SHA256 := {
	"res://assets/music/bgm_title.wav": "f9d09bba9aa2e5ab11f8a1753216480bb86f5c90ee51c55e944c9ee7c9e0c953",
	"res://assets/music/bgm_venue_01_diner.wav": "1c70fba705c48e6df67206115012480b86b2a054b88ce029f6ba4285852c0489",
	"res://assets/music/bgm_venue_01_diner_live.wav": "1d5ce871ae904983367f839e582f6222148f89fa6f4cb3cdc9014ee425d0d73f",
	"res://assets/music/bgm_outburst.wav": "ff0877c1b7c95283c9b41af0654e2d8f1bd5c93ac206a36b3ea0624c78812b30",
	"res://assets/music/bgm_pause_on_hold.wav": "b2441ced9a4f87732e46efa12bdcb165f13d93f9297c48ed9f2a7c0e06413ee0",
	"res://assets/sfx/sfx_going_live.wav": "3e48d22abc742276e08d5bfae94d75f2c1c4a4c8f9f823de913a4fa04a056cd5",
	"res://assets/sfx/sfx_win_venue_dominated.wav": "7f57a52dacac650227ac5e3e395fdd391187120fc2bcc3bc8f7a3c8037ff11c4",
	"res://assets/sfx/sfx_lose_bit_ended.wav": "e1c4e3092e68ba7695f0016aafebee7b06ceac1734a05f7f0407e3c9ec293a48",
}

const MUSIC_IMPORTS := [
	"res://assets/music/bgm_title.wav.import",
	"res://assets/music/bgm_venue_01_diner.wav.import",
	"res://assets/music/bgm_venue_01_diner_live.wav.import",
	"res://assets/music/bgm_outburst.wav.import",
	"res://assets/music/bgm_pause_on_hold.wav.import",
]

const STEREO_SFX_IMPORTS := [
	"res://assets/sfx/sfx_going_live.wav.import",
	"res://assets/sfx/sfx_win_venue_dominated.wav.import",
	"res://assets/sfx/sfx_lose_bit_ended.wav.import",
]


func run(_host) -> void:
	_case = "test_snes_masters"
	if _assert_diner_masters():
		_ok("test_snes_masters")
	_case = "test_snes_live_lock"
	if not await _assert_adaptive():
		return
	print("AUDIO_SNES_OK")


func _assert_diner_masters() -> bool:
	for path in SHA256.keys():
		if not FileAccess.file_exists(path):
			return _fail("missing %s" % path)
		var got := FileAccess.get_sha256(path)
		if got != str(SHA256[path]):
			return _fail("sha256 %s got %s" % [path.get_file(), got])
	for path in MUSIC_IMPORTS:
		if not _import_has(path, true):
			return false
	for path in STEREO_SFX_IMPORTS:
		if not _import_has(path, false):
			return false
	var title := _cached_wav("bgm_title")
	var diner := _cached_wav("bgm_venue_01_diner")
	var live := _cached_wav("bgm_venue_01_diner_live")
	var outburst := _cached_wav("bgm_outburst")
	if title == null or diner == null or live == null or outburst == null:
		return _fail("adaptive bed failed to load")
	if not _wav_stereo(title, 352800, 3175199, 72.0):
		return false
	if not _wav_stereo(diner, 0, 3848727, 87.272743764):
		return false
	if not _wav_stereo(live, 0, 3848727, 87.272743764):
		return false
	if not _wav_stereo(outburst, 0, 1282909, 29.090929705):
		return false
	if absf(diner.get_length() - live.get_length()) > 0.0001:
		return _fail("diner and live lengths differ")
	var pause := AudioStreamWAV.load_from_file("res://assets/music/bgm_pause_on_hold.wav")
	if pause == null or not pause.stereo or pause.mix_rate != 44100:
		return _fail("pause master is not 44.1 kHz stereo")
	if pause.loop_begin != 0 or pause.loop_end != 1282909:
		return _fail("pause loop %s..%s" % [pause.loop_begin, pause.loop_end])
	if not _sfx_stereo("going_live", 2.789614512):
		return false
	if not _sfx_stereo("win_venue_dominated", 3.920793651):
		return false
	if not _sfx_stereo("lose_bit_ended", 4.508934240):
		return false
	for path in ["res://scripts/game_audio.gd", "res://scripts/level_base.gd", "res://scripts/diner_level.gd", "res://scripts/main_menu.gd"]:
		var src := FileAccess.get_file_as_string(path)
		if src.contains("bgm_pause_on_hold"):
			return _fail("pause bed is referenced from %s" % path.get_file())
	print("MASTERS_OK")
	return true


func _import_has(path: String, music: bool) -> bool:
	if not FileAccess.file_exists(path):
		return _fail("missing import %s" % path)
	var text := FileAccess.get_file_as_string(path)
	if not text.contains("force/mono=false"):
		return _fail("%s still forces mono" % path.get_file())
	if music and not text.contains("edit/loop_mode=0"):
		return _fail("%s loop_mode is not Detect From WAV" % path.get_file())
	return true


func _wav_stereo(wav: AudioStreamWAV, loop_begin: int, loop_end: int, length: float) -> bool:
	if wav == null or not wav.stereo or wav.mix_rate != 44100:
		return _fail("wav is not 44.1 kHz stereo")
	if wav.loop_mode != AudioStreamWAV.LOOP_FORWARD:
		return _fail("loop mode %s" % wav.loop_mode)
	if wav.loop_begin != loop_begin or wav.loop_end != loop_end:
		return _fail("loop %s..%s wanted %s..%s" % [wav.loop_begin, wav.loop_end, loop_begin, loop_end])
	if absf(wav.get_length() - length) > 0.0001:
		return _fail("length %s wanted %s" % [wav.get_length(), length])
	return true


func _sfx_stereo(id: String, length: float) -> bool:
	var player := GameAudio._sfx.get(id) as AudioStreamPlayer
	var wav := player.stream as AudioStreamWAV if player != null else null
	if wav == null or not wav.stereo or wav.mix_rate != 44100:
		return _fail("%s is not 44.1 kHz stereo" % id)
	if wav.loop_mode != AudioStreamWAV.LOOP_DISABLED:
		return _fail("%s looped" % id)
	if absf(wav.get_length() - length) > 0.002:
		return _fail("%s length %s" % [id, wav.get_length()])
	return true


func _cached_wav(stem: String) -> AudioStreamWAV:
	var cached: Variant = GameAudio._loop_cache.get(stem)
	return cached as AudioStreamWAV if cached is AudioStreamWAV else null


func _assert_boot_quiet() -> bool:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	if not await _wait_until(2.0, func() -> bool:
		return GameAudio.current_cue() == "bgm_title" and GameAudio.music.playing
	):
		return _fail("title bed did not start")
	var title := GameAudio.music.stream as AudioStreamWAV
	if title == null or title.loop_begin != 352800:
		return _fail("title playback lost its smpl loop")
	print("TITLE_OK pos=", GameAudio.music.get_playback_position())
	return true


func _assert_adaptive() -> bool:
	get_tree().change_scene_to_file("res://scenes/levels/diner.tscn")
	var ready := await _wait_until(4.0, func() -> bool:
		var scene := get_tree().current_scene
		return scene != null and scene.has_method("go_live") and GameAudio.music != null and GameAudio.music.playing and GameAudio.music.stream is AudioStreamWAV
	)
	var level := get_tree().current_scene as LevelBase
	if not ready or level == null:
		var stream_name := "null"
		if GameAudio.music != null and GameAudio.music.stream != null:
			stream_name = GameAudio.music.stream.get_class()
		print("DINER_DEBUG scene=", get_tree().current_scene, " playing=", GameAudio.music.playing if GameAudio.music else false, " stream=", stream_name, " cue=", GameAudio.current_cue(), " stem=", GameAudio._music_stem)
		return _fail("diner bed did not start")
	if GameAudio.current_cue() != "bgm_venue_01_diner":
		return _fail("diner cue %s" % GameAudio.current_cue())
	if not await _wait_until(2.0, func() -> bool:
		return GameAudio.bed_playback_position() > 0.35
	):
		return _fail("diner playback position did not advance")

	var before := GameAudio.bed_playback_position()
	level.go_live("escalate")
	if not level.is_live:
		return _fail("go_live did not set is_live")
	if not GameAudio.playing_sfx().has("going_live"):
		return _fail("going_live stinger did not start")
	if absf(GameAudio.music.volume_db - GameAudio.LIVE_DUCK_DB) > 0.01:
		return _fail("duck volume %s" % GameAudio.music.volume_db)
	if not await _positions_hold(before, "live-on"):
		return false
	if not await _wait_until(1.2, func() -> bool:
		return GameAudio.layer_volume_db(1) > -1.0 and GameAudio.layer_volume_db(0) < -50.0
	):
		return _fail("live crossfade volumes diner=%s live=%s" % [GameAudio.layer_volume_db(0), GameAudio.layer_volume_db(1)])
	if GameAudio.current_cue() != "bgm_venue_01_diner_live":
		return _fail("live cue %s" % GameAudio.current_cue())
	print("LIVE_ON pos=", GameAudio.bed_playback_position(), " live=", GameAudio.live_playback_position())
	_ok("test_snes_live_lock")
	_case = "test_snes_live_return"

	before = GameAudio.bed_playback_position()
	level.is_live = false
	if not await _positions_hold(before, "live-off"):
		return false
	if not await _wait_until(1.2, func() -> bool:
		return GameAudio.layer_volume_db(0) > -1.0 and GameAudio.layer_volume_db(1) < -50.0
	):
		return _fail("crossfade back volumes diner=%s live=%s" % [GameAudio.layer_volume_db(0), GameAudio.layer_volume_db(1)])
	if GameAudio.current_cue() != "bgm_venue_01_diner":
		return _fail("diner cue after live %s" % GameAudio.current_cue())
	print("LIVE_OFF pos=", GameAudio.bed_playback_position())
	_ok("test_snes_live_return")
	_case = "test_snes_outburst_bar"

	if not await _wait_until(BAR + 0.4, func() -> bool:
		var into := fposmod(GameAudio.bed_playback_position(), BAR)
		return into > 0.35 and into < BAR - 0.35
	):
		return _fail("never reached a mid-bar position")
	var requested := GameAudio.bed_playback_position()
	level.heat = HeatTier.MAX
	if not await _wait_until(BAR + 0.5, func() -> bool:
		return GameAudio.outburst_music
	):
		return _fail("outburst music did not start")
	var entry := GameAudio.outburst_entry_position
	var entry_err := GameAudio.seconds_from_bar(entry)
	print("OUTBURST_ENTRY requested=", requested, " entry=", entry, " bar_err=", entry_err)
	if entry_err > POS_SLACK:
		return _fail("outburst entry %s is %s s off the bar" % [entry, entry_err])
	if entry + 0.002 < requested:
		return _fail("outburst entry rewound")
	if entry > requested + BAR + POS_SLACK:
		return _fail("outburst skipped a bar")
	if GameAudio.current_cue() != "bgm_outburst":
		return _fail("outburst cue %s" % GameAudio.current_cue())
	_ok("test_snes_outburst_bar")
	_case = "test_snes_outburst_return"

	var mode_ended := -1.0
	var returned := false
	var wait_start := Time.get_ticks_msec()
	while float(Time.get_ticks_msec() - wait_start) / 1000.0 < 20.0:
		await get_tree().process_frame
		if mode_ended < 0.0 and not level.is_in_outburst:
			mode_ended = float(Time.get_ticks_msec()) / 1000.0
		if mode_ended >= 0.0 and not GameAudio.outburst_music and GameAudio.music.playing:
			returned = true
			break
	if mode_ended < 0.0:
		return _fail("outburst mode did not end")
	if not returned:
		return _fail("music did not return after outburst")
	var back_in := float(Time.get_ticks_msec()) / 1000.0 - mode_ended
	var back_pos := GameAudio.bed_playback_position()
	var back_err := GameAudio.seconds_from_bar(back_pos)
	print("OUTBURST_RETURN after=", back_in, " pos=", back_pos, " bar_err=", back_err, " cue=", GameAudio.current_cue(), " seek=", GameAudio.outburst_return_position)
	if back_in > BAR + 0.25:
		return _fail("return took %s s after the 15 s mode" % back_in)
	if back_err > POS_SLACK:
		return _fail("return position %s is %s s off the bar" % [back_pos, back_err])
	if not level.is_live or GameAudio.current_cue() != "bgm_venue_01_diner_live":
		return _fail("return cue %s live=%s" % [GameAudio.current_cue(), level.is_live])
	if GameAudio.seconds_from_bar(GameAudio.outburst_return_position) > 0.004:
		return _fail("return seek %s is not a bar line" % GameAudio.outburst_return_position)
	_ok("test_snes_outburst_return")
	_case = "test_snes_win_bed_stopped"

	level._win_level()
	await get_tree().process_frame
	if GameAudio.music.playing:
		return _fail("win left the bed playing")
	if not GameAudio.playing_sfx().has("win_venue_dominated"):
		return _fail("win stinger did not play")
	await get_tree().create_timer(1.25).timeout
	if GameAudio.music.playing:
		return _fail("ending request restarted music")
	print("WIN_OK")
	_ok("test_snes_win_bed_stopped")
	_case = "test_snes_lose_bed_stopped"

	var packed: PackedScene = load("res://scenes/levels/diner.tscn")
	var other := packed.instantiate() as LevelBase
	get_tree().root.add_child(other)
	if not await _wait_until(3.0, func() -> bool:
		return GameAudio.music.playing and GameAudio.current_cue() == "bgm_venue_01_diner"
	):
		return _fail("second diner did not restart the bed")
	other.health = 0.0
	await get_tree().process_frame
	if GameAudio.music.playing:
		return _fail("lose left the bed playing")
	if not GameAudio.playing_sfx().has("lose_bit_ended"):
		return _fail("lose stinger did not play")
	print("LOSE_OK")
	_ok("test_snes_lose_bed_stopped")
	return true


func _positions_hold(before: float, tag: String) -> bool:
	var prev := GameAudio.bed_playback_position()
	var saw_stable := absf(prev - before) <= POS_SLACK
	if absf(GameAudio.bed_playback_position() - GameAudio.live_playback_position()) > POS_SLACK:
		return _fail("%s bed/live split at the fade" % tag)
	for _i in 8:
		await get_tree().process_frame
		var now := GameAudio.bed_playback_position()
		var live := GameAudio.live_playback_position()
		if absf(now - live) > POS_SLACK:
			return _fail("%s bed %s live %s" % [tag, now, live])
		if now < before - POS_SLACK:
			return _fail("%s restarted playback %s -> %s" % [tag, before, now])
		if absf(now - prev) <= POS_SLACK:
			saw_stable = true
		prev = now
	if not saw_stable:
		return _fail("%s playback jumped on every frame" % tag)
	print("POS_HOLD ", tag, " before=", before, " now=", prev, " delta_ms=", (prev - before) * 1000.0)
	return true


func _wait_until(seconds: float, pred: Callable) -> bool:
	var start := Time.get_ticks_msec()
	while float(Time.get_ticks_msec() - start) / 1000.0 < seconds:
		if pred.call():
			return true
		await get_tree().process_frame
	return pred.call()


func _ok(name: String) -> void:
	passed.append(name)
	print("PASS %s" % name)


func _fail(msg: String) -> bool:
	failed.append("%s — %s" % [_case, msg])
	print("FAIL %s — %s" % [_case, msg])
	return false
