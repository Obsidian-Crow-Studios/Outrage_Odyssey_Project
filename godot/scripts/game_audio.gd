extends Node

## SFX one-shots + looping BGM. WAV binaries live locally on the Mac.
## Missing files stay silent so F5 still runs without those assets.

const SFX_DIR := "res://assets/sfx/"
const MUSIC_DIR := "res://assets/music/"
const LIVE_DUCK_DB := -6.0
const LIVE_DUCK_HOLD := 2.4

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

var _sfx: Dictionary = {}
var music: AudioStreamPlayer
var music_base_db := 0.0
var _music_stem := ""
var _duck_tween: Tween


func _ready() -> void:
	for id in SFX:
		var player := AudioStreamPlayer.new()
		player.name = String(id)
		player.stream = _load_oneshot(SFX_DIR + str(SFX[id]))
		add_child(player)
		_sfx[id] = player
	music = AudioStreamPlayer.new()
	music.name = "Music"
	music.add_to_group("bgm")
	add_child(music)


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
	if player == null or player.stream == null:
		return
	player.play()


func heat_tick() -> void:
	var player := _sfx.get("heat_tick") as AudioStreamPlayer
	if player == null or player.stream == null:
		return
	# Retrigger-cut: one voice, never stacked.
	player.stop()
	player.play()


func play_bgm(stem: String) -> void:
	var file := stem
	if not file.ends_with(".wav"):
		file += ".wav"
	var id := file.get_basename()
	if _music_stem == id and music and music.playing:
		return
	var stream := _load_loop(MUSIC_DIR + file)
	if stream == null or music == null:
		return
	if _duck_tween and _duck_tween.is_valid():
		_duck_tween.kill()
	_music_stem = id
	music.stream = stream
	music.volume_db = music_base_db
	music.play()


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
