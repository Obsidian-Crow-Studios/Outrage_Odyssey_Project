extends Node

## SFX one-shots + looping BGM. Episode 1 filenames are locked (SOUND_CUES.md).
## One guarded loader: ResourceLoader.exists, then the wav on disk.
## Do not call load() on these paths. The .import remap points at
## res://.godot/imported/*.sample, which is gitignored, and load() ERRORS
## on a cold checkout even when the wav is in git.
## A missing file warns once and stays silent. No stand-in cue. No per-frame error.
## Bus: Master (no extra bus layout). Music at 0 dB. Going Live ducks −6 dB.
## Viral Heat and Outburst are one-shots on top of the venue bed. There is
## no separate Viral/Outburst music switch.

const SFX_DIR := "res://assets/sfx/"
const MUSIC_DIR := "res://assets/music/"
const LIVE_DUCK_DB := -6.0
const LIVE_DUCK_HOLD := 2.4
const BUS := "Master"
## AudioServer fades a stopped voice out on the mix thread. Quit before that
## finishes leaks AudioStreamPlaybackWAV. This is long enough for one mix.
const SHUTDOWN_MIX_SEC := 0.2

const BGM_TITLE := "bgm_title"
const BGM_VENUE_DINER := "bgm_venue_01_diner"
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
var music_base_db := 0.0
var _music_stem := ""
var venue_stem := ""
var _venue_under_rival := ""
var _duck_tween: Tween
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
	for stem in VENUE_BEDS.values():
		_remember_bed(str(stem))
	for stem in EXTRA_BEDS:
		_remember_bed(stem)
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


func shutdown() -> void:
	## Stop voices but keep the WAV alive for one frame. Dropping the stream in
	## the same call orphans AudioStreamPlaybackWAV (refcount 1 at exit).
	if _shut_down:
		return
	_shut_down = true
	if _duck_tween and is_instance_valid(_duck_tween):
		_duck_tween.kill()
	_duck_tween = null
	_stop_player(music)
	for id in _sfx.keys():
		_stop_player(_sfx[id] as AudioStreamPlayer)


func release_streams() -> void:
	if _streams_released:
		return
	_streams_released = true
	_clear_player_stream(music)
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
	if _music_stem == id and music and music.playing and music.stream != null:
		return true
	var stream := _loop_stream(id)
	if music == null or stream == null:
		return false
	if _duck_tween and _duck_tween.is_valid():
		_duck_tween.kill()
	_music_stem = id
	music.stream = stream
	music.volume_db = music_base_db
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


func duck_music(delta_db: float, hold_sec: float) -> void:
	var player := _active_music()
	if player == null:
		return
	if _duck_tween and _duck_tween.is_valid():
		_duck_tween.kill()
	player.volume_db = music_base_db + delta_db
	_duck_tween = create_tween()
	_duck_tween.tween_interval(hold_sec)
	_duck_tween.tween_property(player, "volume_db", music_base_db, 0.35)


func _active_music() -> AudioStreamPlayer:
	if music and is_instance_valid(music) and music.playing:
		return music
	if not is_inside_tree():
		return null
	for n in get_tree().get_nodes_in_group("bgm"):
		if n is AudioStreamPlayer and (n as AudioStreamPlayer).playing:
			return n as AudioStreamPlayer
	return null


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
