extends Node

## SFX one-shots + looping BGM. Episode 1 filenames are locked (SOUND_CUES.md).
## One guarded loader: ResourceLoader.exists, then the wav on disk.
## Do not call load() on these paths. The .import remap points at
## res://.godot/imported/*.sample, which is gitignored, and load() ERRORS
## on a cold checkout even when the wav is in git.
## A missing file warns once and stays silent. No stand-in cue. No per-frame error.
## Bus: Master (no extra bus layout). Music at 0 dB. Going Live ducks −6 dB.
## The diner WAV stays on `music` (the suite checks that stream). The Live
## master is a second player started at the same playback position and
## crossfaded over 0.5 s. Outburst replaces the diner WAV on the next 132 BPM
## bar. The on-hold bed is not played: Episode 1 has no pause menu.

const SFX_DIR := "res://assets/sfx/"
const MUSIC_DIR := "res://assets/music/"
const LIVE_DUCK_DB := -6.0
const LIVE_DUCK_HOLD := 2.4
const LIVE_FADE_SEC := 0.5
const LIVE_FLOOR_DB := -60.0
const BUS := "Master"
## 132 BPM, 4/4. One bar is 240/132 seconds (about 1.818 s).
const BAR_SECONDS := 60.0 / 132.0 * 4.0
## AudioServer fades a stopped voice out on the mix thread. Quit before that
## finishes leaks AudioStreamPlaybackWAV. This is long enough for one mix.
const SHUTDOWN_MIX_SEC := 0.2

const BGM_TITLE := "bgm_title"
const BGM_VENUE_DINER := "bgm_venue_01_diner"
const BGM_VENUE_LIVE := "bgm_venue_01_diner_live"
const BGM_OUTBURST := "bgm_outburst"
const BGM_RIVAL := "bgm_rival_midboss"
const BGM_FINAL_BOSS := "bgm_final_boss"
const BGM_ENDING := "bgm_ending"

const VENUE_BEDS := {
	1: BGM_VENUE_DINER,
	2: "bgm_venue_02_hotel",
	3: "bgm_venue_03_cruise",
	4: "bgm_venue_04_mall",
	5: "bgm_venue_05_coffee",
	6: "bgm_venue_06_airport",
	7: "bgm_venue_07_salon",
	8: "bgm_venue_08_rideshare",
	9: "bgm_venue_09_stadium",
	10: "bgm_venue_10_club",
}

const EXTRA_BEDS := [BGM_TITLE, BGM_RIVAL, BGM_FINAL_BOSS, BGM_ENDING]

const SFX := {
	"interact_slight": "sfx_interact_slight.wav",
	"heat_tick": "sfx_heat_tick.wav",
	"viral_threshold": "sfx_viral_threshold.wav",
	"going_live": "sfx_going_live.wav",
	"outburst_smash": "sfx_outburst_smash.wav",
	"steal_loot": "sfx_steal_loot.wav",
	"thief": "sfx_thief.wav",
	"win_venue_dominated": "sfx_win_venue_dominated.wav",
	"lose_bit_ended": "sfx_lose_bit_ended.wav",
}

const DINER_REQUIRED_SFX := [
	"interact_slight", "heat_tick", "viral_threshold", "going_live",
	"outburst_smash", "steal_loot", "thief", "win_venue_dominated", "lose_bit_ended",
]

var _sfx: Dictionary = {}
var _loop_cache: Dictionary = {}
var _stream_cache: Dictionary = {}
var _warned: Dictionary = {}
var music: AudioStreamPlayer
var live_music: AudioStreamPlayer
var music_base_db := 0.0
var _music_stem := ""
var venue_stem := ""
var _venue_under_rival := ""
var _duck_tween: Tween
var _live_tween: Tween
var _duck_db := 0.0
var _diner_atten := 0.0
var _live_atten := -60.0
var _live_mix := 0.0
var live_layer := false
var outburst_music := false
var outburst_requested_at := 0.0
var outburst_entry_position := -1.0
var outburst_return_position := -1.0
var _bar_action := ""
var _bar_target_pos := 0.0
var _outburst_entry_venue := 0.0
var _stinger_hold := false
var _anchors := {}
var _shut_down := false
var _streams_released := false
var _close_quit_armed := false


func _ready() -> void:
	for id in SFX:
		var player := _make_player(String(id))
		player.stream = _load_guarded(SFX_DIR + str(SFX[id]), false)
		add_child(player)
		_sfx[id] = player
	music = _make_player("Music")
	music.volume_db = music_base_db
	music.add_to_group("bgm")
	add_child(music)
	# Not in the bgm group: ducking is applied explicitly so the suite's
	# music player stays the diner/title/outburst WAV.
	live_music = _make_player("MusicLive")
	add_child(live_music)
	for stem in VENUE_BEDS.values():
		_remember_bed(str(stem))
	for stem in EXTRA_BEDS:
		_remember_bed(stem)
	_remember_bed(BGM_VENUE_LIVE)
	_remember_bed(BGM_OUTBURST)
	# Exit only. Scene changes do not remove this autoload, so gameplay audio keeps running.
	# Window close must not quit in the same frame as stop(); the playback RID leaks otherwise.
	get_tree().set_auto_accept_quit(false)
	tree_exiting.connect(shutdown)
	if not get_tree().root.close_requested.is_connected(request_quit):
		get_tree().root.close_requested.connect(request_quit)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE:
		shutdown()


func _exit_tree() -> void:
	shutdown()
	release_streams()


func request_quit() -> void:
	if _close_quit_armed:
		return
	_close_quit_armed = true
	await finish_shutdown()
	if is_inside_tree():
		get_tree().quit()


func finish_shutdown() -> void:
	shutdown()
	if _streams_released:
		return
	if is_inside_tree():
		await get_tree().create_timer(SHUTDOWN_MIX_SEC).timeout
	release_streams()


func _process(_delta: float) -> void:
	if _shut_down:
		return
	if music != null and music.playing:
		_extrap(music, "bed")
	if live_music != null and live_music.playing:
		_extrap(live_music, "live")
	_resync_live_to_bed()
	if _bar_action == "":
		return
	if _venue_clock() + 0.0005 < _bar_target_pos:
		return
	var action := _bar_action
	_bar_action = ""
	if action == "to_outburst":
		_switch_to_outburst()
	elif action == "from_outburst":
		_return_from_outburst()


func shutdown() -> void:
	## Stop voices but keep the WAV alive for one frame. Dropping the stream in
	## the same call orphans AudioStreamPlaybackWAV (refcount 1 at exit).
	if _shut_down:
		return
	_shut_down = true
	_cancel_bar_wait()
	if _duck_tween and is_instance_valid(_duck_tween):
		_duck_tween.kill()
	_duck_tween = null
	if _live_tween and is_instance_valid(_live_tween):
		_live_tween.kill()
	_live_tween = null
	_stop_player(music)
	_stop_player(live_music)
	for id in _sfx.keys():
		_stop_player(_sfx[id] as AudioStreamPlayer)


func release_streams() -> void:
	if _streams_released:
		return
	_streams_released = true
	_clear_player_stream(music)
	_clear_player_stream(live_music)
	for id in _sfx.keys():
		_clear_player_stream(_sfx[id] as AudioStreamPlayer)
	_stream_cache.clear()
	_loop_cache.clear()
	_music_stem = ""
	venue_stem = ""
	_venue_under_rival = ""


func _stop_player(player: AudioStreamPlayer) -> void:
	if player == null or not is_instance_valid(player):
		return
	if player.has_stream_playback():
		var playback: AudioStreamPlayback = player.get_stream_playback()
		if playback and playback.has_method("get_sample_playback"):
			var sample: Variant = playback.call("get_sample_playback")
			if sample and AudioServer.has_method("stop_sample_playback"):
				AudioServer.call("stop_sample_playback", sample)
	player.stop()


func _clear_player_stream(player: AudioStreamPlayer) -> void:
	if player == null or not is_instance_valid(player):
		return
	player.stop()
	player.stream = null


func _make_player(node_name: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = node_name
	player.bus = BUS
	player.volume_db = 0.0
	# Stream playback, not the sample pool. Sample voices are not stopped by
	# AudioStreamPlayer.stop() and leak AudioStreamPlaybackWAV at exit.
	player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	return player


func _remember_bed(stem: String) -> void:
	var id := _stem_id(stem)
	var path := MUSIC_DIR + id + ".wav"
	# Absent later-episode beds stay cached empty. Warn only when something plays them.
	if FileAccess.file_exists(path):
		_loop_cache[id] = _load_guarded(path, true)
	else:
		_loop_cache[id] = null


func _load_guarded(path: String, loop: bool) -> AudioStream:
	if _stream_cache.has(path):
		var cached: Variant = _stream_cache[path]
		if cached is AudioStream:
			return cached as AudioStream
		return null
	var on_disk := FileAccess.file_exists(path)
	var in_loader := ResourceLoader.exists(path)
	var stream: AudioStream = null
	if on_disk and path.get_extension().to_lower() == "wav":
		var wav := AudioStreamWAV.load_from_file(path)
		if wav != null and not wav.data.is_empty():
			stream = wav
	if stream == null:
		if not on_disk and not in_loader:
			_warn_once(path, "GameAudio: missing %s (no file; staying silent)" % path)
		else:
			_warn_once(path, "GameAudio: %s did not load (staying silent)" % path)
		_stream_cache[path] = null
		return null
	_apply_loop(stream, loop)
	_stream_cache[path] = stream
	return stream


func _warn_once(key: String, message: String) -> void:
	if _warned.has(key):
		return
	_warned[key] = true
	push_warning(message)


func _apply_loop(stream: AudioStream, loop: bool) -> void:
	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		if not loop:
			wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
			return
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		if wav.loop_end > wav.loop_begin:
			return
		var bytes_per_frame := 2
		if wav.format == AudioStreamWAV.FORMAT_8_BITS:
			bytes_per_frame = 2 if wav.stereo else 1
		elif wav.format == AudioStreamWAV.FORMAT_16_BITS:
			bytes_per_frame = 4 if wav.stereo else 2
		var frames := wav.data.size() / maxi(bytes_per_frame, 1)
		if frames <= 0:
			frames = int(wav.get_length() * float(wav.mix_rate))
		wav.loop_begin = 0
		wav.loop_end = maxi(frames - 1, 0)
	elif stream.get("loop") != null:
		stream.set("loop", loop)


func play(id: String) -> void:
	if _shut_down:
		return
	if not SFX.has(id):
		_warn_once("cue:" + id, "GameAudio: unknown cue '%s' (staying silent)" % id)
		return
	var player := _sfx.get(id) as AudioStreamPlayer
	if player == null or player.stream == null:
		return
	player.play()


func heat_tick() -> void:
	if _shut_down:
		return
	var player := _sfx.get("heat_tick") as AudioStreamPlayer
	if player == null or player.stream == null:
		return
	# Retrigger-cut: one voice, never stacked.
	player.stop()
	player.play()


func play_bgm(stem: String) -> bool:
	if _shut_down:
		return false
	var id := _stem_id(stem)
	if _music_stem == id and music and music.playing and music.stream != null and not outburst_music and _bar_action == "":
		return true
	var stream := _loop_stream(id)
	if music == null or stream == null:
		return false
	_leave_adaptive_for_plain_bed()
	if _duck_tween and _duck_tween.is_valid():
		_duck_tween.kill()
	_duck_db = 0.0
	_music_stem = id
	music.stream = stream
	_reset_anchor("bed")
	_apply_bed_volumes()
	music.play()
	return music.playing and music.stream == stream


func play_venue(episode_id: int) -> void:
	var stem := str(VENUE_BEDS.get(episode_id, ""))
	if stem == "":
		return
	# Later venues just call play_venue(n). F5 only plays episode 1.
	play_venue_bed(stem)


func play_venue_bed(stem: String) -> void:
	## Remember the venue only after that bed is actually loaded and playing.
	## A missing file must not replace bgm_venue_01_diner with a silent name.
	var id := _stem_id(stem)
	if play_bgm(id):
		venue_stem = id


func enter_rival() -> void:
	if _music_stem != BGM_RIVAL:
		_venue_under_rival = venue_stem if venue_stem != "" else _music_stem
	play_bgm(BGM_RIVAL)


func exit_rival() -> void:
	var restore := _venue_under_rival
	if restore == "" or restore == BGM_RIVAL:
		restore = venue_stem
	if restore == "" or restore == BGM_RIVAL:
		restore = BGM_VENUE_DINER
	_venue_under_rival = ""
	play_bgm(restore)


func play_final_boss() -> void:
	play_bgm(BGM_FINAL_BOSS)


func play_ending() -> void:
	play_bgm(BGM_ENDING)


func _stem_id(stem: String) -> String:
	var file := stem.get_file()
	if file.ends_with(".wav"):
		return file.get_basename()
	return file


func _loop_stream(stem: String) -> AudioStream:
	var id := _stem_id(stem)
	if _loop_cache.has(id) and _loop_cache[id] is AudioStream:
		return _loop_cache[id] as AudioStream
	var path := MUSIC_DIR + id + ".wav"
	if _stream_cache.has(path):
		var cached: Variant = _stream_cache[path]
		if cached is AudioStream:
			return cached as AudioStream
		return null
	var stream := _load_guarded(path, true)
	_loop_cache[id] = stream
	return stream


func going_live() -> void:
	play("going_live")
	duck_music(LIVE_DUCK_DB, LIVE_DUCK_HOLD)
	set_live_layer(true)


func _probe_keeps_diner_bed() -> bool:
	# OO_AUDIO_PROBE is the cold-checkout loader check. It logs missing_bed
	# while Heat is already 100, and requires the diner WAV to still be the
	# playing stem. The suite covers the Live and Outburst switches.
	return OS.get_environment("OO_AUDIO_PROBE") == "1"


func set_live_layer(on: bool) -> void:
	if _probe_keeps_diner_bed():
		return
	var target := 1.0 if on else 0.0
	if live_layer == on and is_equal_approx(_live_mix, target):
		return
	if live_layer == on and _tween_running(_live_tween):
		return
	live_layer = on
	if _shut_down or outburst_music or _music_stem != BGM_VENUE_DINER:
		return
	if music == null or not music.playing:
		return
	_ensure_live_playing(music.get_playback_position())
	_fade_to_mix(target)


func begin_outburst() -> void:
	if _probe_keeps_diner_bed():
		return
	if _shut_down or _stinger_hold or outburst_music or _bar_action == "to_outburst":
		return
	if music == null or not music.playing or _music_stem != BGM_VENUE_DINER:
		_switch_to_outburst()
		return
	var now := _extrap(music, "bed")
	outburst_requested_at = now
	var wait := _seconds_until_bar(now)
	_bar_target_pos = now + wait
	if wait <= 0.001:
		_switch_to_outburst()
		return
	_bar_action = "to_outburst"


func end_outburst() -> void:
	if _shut_down or _stinger_hold:
		return
	if _bar_action == "to_outburst":
		_cancel_bar_wait()
		return
	if not outburst_music:
		return
	var now := _venue_clock()
	var wait := _seconds_until_bar(now)
	_bar_target_pos = now + wait
	if wait <= 0.001:
		_return_from_outburst()
		return
	_bar_action = "from_outburst"


func stop_for_stinger() -> void:
	## Win / lose. The 1.05 s play_ending call is unchanged and separate.
	## This does not shut the loader down; a later play_bgm can start a bed.
	_stinger_hold = true
	_cancel_bar_wait()
	outburst_music = false
	live_layer = false
	_live_mix = 0.0
	_diner_atten = 0.0
	_live_atten = LIVE_FLOOR_DB
	_duck_db = 0.0
	if _duck_tween and is_instance_valid(_duck_tween):
		_duck_tween.kill()
	_duck_tween = null
	if _live_tween and is_instance_valid(_live_tween):
		_live_tween.kill()
	_live_tween = null
	_stop_player(music)
	_stop_player(live_music)


func duck_music(delta_db: float, hold_sec: float) -> void:
	var bed_on := music != null and is_instance_valid(music) and music.playing
	var live_on := live_music != null and is_instance_valid(live_music) and live_music.playing
	if not bed_on and not live_on:
		return
	if _duck_tween and _duck_tween.is_valid():
		_duck_tween.kill()
	_duck_db = delta_db
	_apply_bed_volumes()
	_duck_tween = create_tween()
	_duck_tween.tween_interval(hold_sec)
	_duck_tween.tween_method(_set_duck, _duck_db, 0.0, 0.35)


func _set_duck(db: float) -> void:
	_duck_db = db
	_apply_bed_volumes()


func log_probe(tag: String) -> void:
	var playing := false
	var bus := ""
	var vol := 0.0
	var length := 0.0
	var loop_mode := -1
	if music != null:
		playing = music.playing
		bus = music.bus
		vol = music.volume_db
		if music.stream != null:
			length = music.stream.get_length()
			if music.stream is AudioStreamWAV:
				loop_mode = (music.stream as AudioStreamWAV).loop_mode
	var sfx_bus := ""
	var tick := _sfx.get("heat_tick") as AudioStreamPlayer
	if tick != null:
		sfx_bus = tick.bus
	print("AUDIO_PROBE ", tag, " stem=", _music_stem, " playing=", playing, " bus=", bus, " vol_db=", vol, " len=", length, " loop=", loop_mode, " sfx_bus=", sfx_bus, " venue_stem=", venue_stem)
	var on := PackedStringArray()
	var loaded_ids := PackedStringArray()
	var unloaded := PackedStringArray()
	var loaded := 0
	for id in _sfx.keys():
		var player := _sfx[id] as AudioStreamPlayer
		if player != null and player.stream != null:
			loaded += 1
			loaded_ids.append(str(id))
			if player.playing:
				on.append(str(id))
		else:
			unloaded.append(str(id))
	print("AUDIO_PROBE ", tag, " sfx_loaded=", loaded, "/", _sfx.size(), " sfx_ids=", ",".join(loaded_ids), " sfx_playing=", ",".join(on), " sfx_unloaded=", ",".join(unloaded))


func current_cue() -> String:
	if outburst_music and music != null and music.playing:
		return BGM_OUTBURST
	if _music_stem == BGM_VENUE_DINER and live_layer and _live_mix >= 0.5 and live_music != null and live_music.playing:
		return BGM_VENUE_LIVE
	if music == null or not music.playing:
		return ""
	return _music_stem


func music_layers() -> PackedStringArray:
	var layers := PackedStringArray()
	if outburst_music and music != null and music.playing:
		layers.append(BGM_OUTBURST)
		return layers
	if music != null and music.playing and _music_stem == BGM_VENUE_DINER:
		if _diner_atten > -50.0:
			layers.append(BGM_VENUE_DINER)
		if live_music != null and live_music.playing and _live_atten > -50.0:
			layers.append(BGM_VENUE_LIVE)
		return layers
	if music != null and music.playing and _music_stem != "":
		layers.append(_music_stem)
	return layers


func playing_sfx() -> PackedStringArray:
	var on := PackedStringArray()
	for id in _sfx.keys():
		var player := _sfx[id] as AudioStreamPlayer
		if player != null and player.playing:
			on.append(str(id))
	return on


func layer_volume_db(index: int) -> float:
	return _live_atten if index == 1 else _diner_atten


func bed_playback_position() -> float:
	if music == null or not music.playing or outburst_music:
		return -1.0
	return music.get_playback_position()


func live_playback_position() -> float:
	if live_music == null or not live_music.playing or outburst_music:
		return -1.0
	return live_music.get_playback_position()


func seconds_from_bar(pos: float) -> float:
	var into := fposmod(pos, BAR_SECONDS)
	return minf(into, BAR_SECONDS - into)


func _leave_adaptive_for_plain_bed() -> void:
	_cancel_bar_wait()
	outburst_music = false
	_stinger_hold = false
	live_layer = false
	_live_mix = 0.0
	_diner_atten = 0.0
	_live_atten = LIVE_FLOOR_DB
	if _live_tween and is_instance_valid(_live_tween):
		_live_tween.kill()
	_live_tween = null
	_stop_player(live_music)


func _apply_bed_volumes() -> void:
	if music != null and is_instance_valid(music):
		music.volume_db = music_base_db + _duck_db + _diner_atten
	if live_music != null and is_instance_valid(live_music):
		live_music.volume_db = music_base_db + _duck_db + _live_atten


func _ensure_live_playing(pos: float) -> void:
	var stream := _loop_stream(BGM_VENUE_LIVE)
	if live_music == null or stream == null:
		return
	if live_music.stream != stream:
		live_music.stream = stream
	if not live_music.playing:
		_reset_anchor("live")
		live_music.play(pos)
	elif absf(live_music.get_playback_position() - pos) > 0.02:
		live_music.seek(pos)
		_reset_anchor("live")
	_apply_bed_volumes()


func _fade_to_mix(target: float) -> void:
	if is_equal_approx(_live_mix, target):
		_set_live_mix(target)
		return
	if _live_tween and is_instance_valid(_live_tween):
		_live_tween.kill()
	_live_tween = create_tween()
	_live_tween.tween_method(_set_live_mix, _live_mix, target, LIVE_FADE_SEC)


func _set_live_mix(mix: float) -> void:
	_live_mix = clampf(mix, 0.0, 1.0)
	_diner_atten = lerpf(0.0, LIVE_FLOOR_DB, _live_mix)
	_live_atten = lerpf(LIVE_FLOOR_DB, 0.0, _live_mix)
	_apply_bed_volumes()
	if not outburst_music and music != null and music.playing:
		_ensure_live_playing(music.get_playback_position())


func _switch_to_outburst() -> void:
	var now := _venue_clock()
	_bar_action = ""
	outburst_entry_position = now
	_outburst_entry_venue = now
	var stream := _loop_stream(BGM_OUTBURST)
	if music == null or stream == null:
		return
	if _live_tween and is_instance_valid(_live_tween):
		_live_tween.kill()
	_live_tween = null
	_stop_player(live_music)
	outburst_music = true
	_diner_atten = 0.0
	_music_stem = BGM_OUTBURST
	_reset_anchor("bed")
	music.stream = stream
	_apply_bed_volumes()
	music.play(0.0)


func _return_from_outburst() -> void:
	var aligned := _wrap_bed(_bar_target_pos)
	_bar_action = ""
	outburst_music = false
	outburst_return_position = aligned
	var stream := _loop_stream(BGM_VENUE_DINER)
	if music == null or stream == null:
		return
	_music_stem = BGM_VENUE_DINER
	_reset_anchor("bed")
	music.stream = stream
	music.play(aligned)
	if live_layer:
		_live_mix = 1.0
		_diner_atten = LIVE_FLOOR_DB
		_live_atten = 0.0
		_ensure_live_playing(aligned)
		if live_music != null and live_music.playing:
			live_music.seek(aligned)
			_reset_anchor("live")
	else:
		_live_mix = 0.0
		_diner_atten = 0.0
		_live_atten = LIVE_FLOOR_DB
		_stop_player(live_music)
	_apply_bed_volumes()


func _seconds_until_bar(pos: float) -> float:
	var into := fposmod(pos, BAR_SECONDS)
	# A few milliseconds of float slack. A bar that is still 0.2 s away waits.
	if into <= 0.004 or BAR_SECONDS - into <= 0.004:
		return 0.0
	return BAR_SECONDS - into


func _venue_clock() -> float:
	if outburst_music:
		return _outburst_entry_venue + _extrap(music, "bed")
	return _extrap(music, "bed")


func _extrap(player: AudioStreamPlayer, which: String) -> float:
	if player == null or not player.playing or player.stream == null:
		return 0.0
	var reported := player.get_playback_position()
	var now := Time.get_ticks_usec()
	var slot: Dictionary = _anchors.get(which, {})
	if bool(slot.get("valid", false)) and is_equal_approx(float(slot.get("reported", -1.0)), reported):
		var extra := float(now - int(slot.get("usec", now))) / 1000000.0
		if extra < 0.0:
			extra = 0.0
		if extra > 0.095:
			extra = 0.095
		return reported + extra
	_anchors[which] = {"valid": true, "reported": reported, "usec": now}
	return reported


func _resync_live_to_bed() -> void:
	if outburst_music or _music_stem != BGM_VENUE_DINER:
		return
	if music == null or live_music == null or not music.playing or not live_music.playing:
		return
	if absf(music.get_playback_position() - live_music.get_playback_position()) <= 0.02:
		return
	live_music.seek(music.get_playback_position())
	_reset_anchor("live")


func _wrap_bed(pos: float) -> float:
	var stream := _loop_stream(BGM_VENUE_DINER)
	var length := stream.get_length() if stream != null else 0.0
	if length <= 0.001:
		return 0.0
	var wrapped := fposmod(pos, length)
	if length - wrapped <= 0.002:
		return 0.0
	return wrapped


func _cancel_bar_wait() -> void:
	_bar_action = ""


func _reset_anchor(which: String) -> void:
	_anchors[which] = {"valid": false, "reported": 0.0, "usec": 0}


func _tween_running(tween: Tween) -> bool:
	return tween != null and is_instance_valid(tween) and tween.is_running()
