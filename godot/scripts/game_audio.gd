extends Node

## SFX one-shots + looping BGM. Episode 1 diner SFX and `bgm_venue_01_diner`
## are committed masters at locked filenames (SOUND_CUES.md). Diner masters
## must load and play — no silent no-op when the wav is in git.
## Sound Engineer: sfx_interact_slight ~95ms; sfx_outburst_smash ~0.45s.

const SFX_DIR := "res://assets/sfx/"
const MUSIC_DIR := "res://assets/music/"
const LIVE_DUCK_DB := -6.0
const LIVE_DUCK_HOLD := 2.4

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
var music: AudioStreamPlayer
var music_base_db := 0.0
var _music_stem := ""
var venue_stem := ""
var _venue_under_rival := ""
var _duck_tween: Tween


func _ready() -> void:
	for id in SFX:
		var player := AudioStreamPlayer.new()
		player.name = String(id)
		player.bus = "Master"
		player.stream = _load_oneshot(SFX_DIR + str(SFX[id]))
		add_child(player)
		_sfx[id] = player
	music = AudioStreamPlayer.new()
	music.name = "Music"
	music.bus = "Master"
	music.add_to_group("bgm")
	add_child(music)
	for stem in VENUE_BEDS.values():
		_loop_cache[stem] = _load_loop(MUSIC_DIR + str(stem) + ".wav")
	for stem in EXTRA_BEDS:
		_loop_cache[stem] = _load_loop(MUSIC_DIR + stem + ".wav")
	_assert_diner_masters()


func _assert_diner_masters() -> void:
	for id in DINER_REQUIRED_SFX:
		var player := _sfx.get(id) as AudioStreamPlayer
		var path := SFX_DIR + str(SFX[id])
		if player == null or player.stream == null:
			push_error("GameAudio: diner SFX master did not load: %s (%s). Silent no-op is not allowed." % [id, path])
	if _loop_cache.get(BGM_VENUE_DINER) == null:
		push_error("GameAudio: diner BGM master did not load: %s. Silent no-op is not allowed." % (MUSIC_DIR + BGM_VENUE_DINER + ".wav"))


func _load_oneshot(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var stream: Variant = load(path)
	if stream is AudioStreamWAV:
		(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_DISABLED
	elif stream is AudioStream and stream.get("loop") != null:
		stream.set("loop", false)
	return stream as AudioStream


func play(id: String) -> void:
	var player := _sfx.get(id) as AudioStreamPlayer
	if player == null:
		push_error("GameAudio: unknown cue '%s'" % id)
		return
	if player.stream == null:
		push_error("GameAudio: cue '%s' has no stream at %s — refusing silent no-op" % [id, SFX_DIR + str(SFX.get(id, ""))])
		return
	player.play()


func heat_tick() -> void:
	var player := _sfx.get("heat_tick") as AudioStreamPlayer
	if player == null or player.stream == null:
		push_error("GameAudio: heat_tick has no stream — refusing silent no-op")
		return
	# Retrigger-cut: one voice, never stacked.
	player.stop()
	player.play()


func play_bgm(stem: String) -> void:
	var id := _stem_id(stem)
	if _music_stem == id and music and music.playing:
		return
	var stream := _loop_stream(id)
	if music == null:
		push_error("GameAudio: music player missing")
		return
	if stream == null:
		if id == BGM_VENUE_DINER:
			push_error("GameAudio: diner BGM has no stream — refusing silent no-op")
		return
	if _duck_tween and _duck_tween.is_valid():
		_duck_tween.kill()
	_music_stem = id
	music.stream = stream
	music.volume_db = music_base_db
	music.play()


func play_venue(episode_id: int) -> void:
	var stem := str(VENUE_BEDS.get(episode_id, ""))
	if stem == "":
		return
	# Later venues just call play_venue(n). F5 only plays episode 1.
	play_venue_bed(stem)


func play_venue_bed(stem: String) -> void:
	venue_stem = _stem_id(stem)
	play_bgm(venue_stem)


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
	if _loop_cache.has(id) and _loop_cache[id] != null:
		return _loop_cache[id] as AudioStream
	var stream := _load_loop(MUSIC_DIR + id + ".wav")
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


func _load_loop(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var stream: Variant = load(path)
	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		if wav.loop_end <= wav.loop_begin:
			var frames := int(wav.get_length() * float(wav.mix_rate))
			if frames <= 0:
				var bytes_per_frame := 4 if wav.stereo else 2
				frames = wav.data.size() / max(bytes_per_frame, 1)
			wav.loop_begin = 0
			wav.loop_end = max(frames - 1, 0)
	elif stream is AudioStream and stream.get("loop") != null:
		stream.set("loop", true)
	return stream as AudioStream
