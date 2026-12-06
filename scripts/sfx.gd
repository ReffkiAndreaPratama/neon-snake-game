class_name SnakeSfx
extends Node
## SFX & musik prosedural untuk Neon Snake: semua suara dibuat saat runtime.

const RATE := 22050

var muted := false

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _music_player: AudioStreamPlayer
var _music_stream: AudioStreamWAV
var _want_music := false


func _ready() -> void:
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_music_player = AudioStreamPlayer.new()
	_music_player.volume_db = -8.0
	add_child(_music_player)

	_streams["eat"] = _to_wav(_arp([659.25, 987.77], 0.05))
	_streams["die"] = _to_wav(_arp([392.0, 311.13, 233.08, 174.61], 0.12))
	_streams["start"] = _to_wav(_arp([523.25, 783.99], 0.06))
	_streams["best"] = _to_wav(_arp([523.25, 659.25, 783.99, 1046.5], 0.09))


func play(sound: String) -> void:
	if muted or not _streams.has(sound) or _players.is_empty():
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _streams[sound]
	p.play()


func start_music() -> void:
	_want_music = true
	_ensure_music()
	if muted:
		return
	_music_player.stream = _music_stream
	if not _music_player.playing:
		_music_player.play()


func stop_music() -> void:
	_want_music = false
	_music_player.stop()


func set_muted(m: bool) -> void:
	muted = m
	if m:
		_music_player.stop()
	elif _want_music:
		_music_player.play()


# ------------------------------------------------------------------ musik

func _ensure_music() -> void:
	if _music_stream != null:
		return
	var beat := 60.0 / 120.0
	var bars := 4
	var total := int(beat * 4.0 * bars * RATE)
	var tail := int(beat * RATE)
	var buf := PackedFloat32Array()
	buf.resize(total + tail)
	var chords := [
		[196.00, 233.08, 293.66],
		[164.81, 196.00, 246.94],
		[130.81, 164.81, 196.00],
		[174.61, 220.00, 261.63],
	]
	for bar in bars:
		var chord: Array = chords[bar]
		var root: float = float(chord[0]) * 0.5
		for b in 4:
			var at := int((bar * 4.0 + b) * beat * RATE)
			_mix(buf, at, _tone(root, beat * 0.9, "square", 0.075, 3.5))
			_mix(buf, at, _noise(0.03, 0.022))
		for e in 8:
			var at2 := int((bar * 4.0 + e * 0.5) * beat * RATE)
			_mix(buf, at2, _tone(float(chord[e % 3]) * 2.0, beat * 0.38, "sine", 0.045, 7.0))
	var out := PackedFloat32Array()
	out.resize(total)
	for i in total:
		out[i] = buf[i]
	for i in tail:
		if i < total:
			out[i] += buf[total + i]
	_music_stream = _to_wav(out)
	_music_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_music_stream.loop_end = total


func _mix(out: PackedFloat32Array, at: int, samples: PackedFloat32Array) -> void:
	for i in samples.size():
		var j := at + i
		if j >= 0 and j < out.size():
			out[j] += samples[i]


# ------------------------------------------------------------------ sintesis

func _tone(freq: float, dur: float, wave: String, vol: float, decay := 6.0) -> PackedFloat32Array:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in n:
		var t := float(i) / float(n)
		phase += TAU * freq / float(RATE)
		var s := sin(phase) if wave == "sine" else (1.0 if sin(phase) >= 0.0 else -1.0)
		out[i] = s * exp(-decay * t) * (1.0 - t) * vol
	return out


func _noise(dur: float, vol: float) -> PackedFloat32Array:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / float(n)
		out[i] = randf_range(-1.0, 1.0) * exp(-28.0 * t) * vol
	return out


func _arp(freqs: Array, note_dur: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for f in freqs:
		out.append_array(_tone(float(f), note_dur, "square", 0.16, 5.0))
	return out


func _to_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = bytes
	return w
