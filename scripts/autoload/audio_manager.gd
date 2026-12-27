extends Node
## Synthesizes crisp tactile scrapbook & eldritch SFX procedurally into AudioStreamWAV.
## Zero external audio files needed — keeps the APK tiny and responsive.

const SAMPLE_RATE: int = 22050

var _streams: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _voice_player: AudioStreamPlayer
var _enabled: bool = true


func _ready() -> void:
	for i in range(6):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	_voice_player = AudioStreamPlayer.new()
	add_child(_voice_player)
	if DisplayServer.get_name() == "headless":
		return
	_build_streams()


func set_enabled(enabled: bool) -> void:
	_enabled = enabled


func is_enabled() -> bool:
	return _enabled


func play_voice(voice_id: String) -> bool:
	if not _enabled or voice_id == "" or DisplayServer.get_name() == "headless":
		return false
	var path: String = "res://assets/voice/%s.wav" % voice_id
	if not ResourceLoader.exists(path):
		return false
	var stream: AudioStream = load(path)
	if stream == null:
		return false
	_voice_player.stop()
	_voice_player.stream = stream
	_voice_player.volume_db = 0.0
	_voice_player.play()
	return true


func stop_voice() -> void:
	if is_instance_valid(_voice_player):
		_voice_player.stop()


func play(sfx_name: String, volume_db: float = -4.0, pitch_variance: float = 0.06) -> void:
	if not _enabled or DisplayServer.get_name() == "headless":
		return
	if not _streams.has(sfx_name):
		return
	var stream: AudioStreamWAV = _streams[sfx_name]
	var player: AudioStreamPlayer = _get_free_player()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = randf_range(1.0 - pitch_variance, 1.0 + pitch_variance)
	player.play()


func _get_free_player() -> AudioStreamPlayer:
	for p in _pool:
		if not p.playing:
			return p
	return _pool[0]


func _build_streams() -> void:
	_streams["card_tap"] = _make_click(0.06, 520.0, 220.0, 0.35)
	_streams["paper_tear"] = _make_tear(0.28)
	_streams["stage_tear"] = _make_stage_tear(0.45)
	_streams["hit_heavy"] = _make_thump(0.22, 130.0, 38.0, 0.7)
	_streams["hit_light"] = _make_thump(0.11, 210.0, 68.0, 0.45)
	_streams["ward"] = _make_chime(0.24, 330.0, 495.0, 0.3)
	_streams["support"] = _make_chime(0.32, 440.0, 660.0, 0.28)
	_streams["dread"] = _make_bell(0.55, 196.0, 0.42)
	_streams["phase_shift"] = _make_bell(0.90, 146.8, 0.60)
	_streams["page_turn"] = _make_rustle(0.14)
	_streams["victory"] = _make_chord([293.66, 369.99, 440.0, 587.33], 0.95)
	_streams["defeat"] = _make_chord([220.0, 261.63, 311.13, 196.0], 0.85)


func _pack_pcm16(samples: PackedFloat32Array) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in range(samples.size()):
		var v: int = clampi(int(samples[i] * 32767.0), -32767, 32767)
		bytes.encode_s16(i * 2, v)
	wav.data = bytes
	return wav


func _make_click(dur: float, f0: float, f1: float, amp: float) -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		var freq: float = lerpf(f0, f1, t)
		phase += TAU * freq / SAMPLE_RATE
		var env: float = pow(1.0 - t, 2.8)
		out[i] = (sin(phase) * 0.65 + randf_range(-1.0, 1.0) * 0.35) * env * amp
	return _pack_pcm16(out)


func _make_rustle(dur: float) -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var prev: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		var env: float = sin(t * PI) * (1.0 - t * 0.4)
		var noise: float = randf_range(-1.0, 1.0)
		var hp: float = noise - prev * 0.82
		prev = noise
		out[i] = clampf(hp * env * 0.28, -1.0, 1.0)
	return _pack_pcm16(out)


func _make_tear(dur: float) -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		# Ripping texture: modulated bursty band-passed noise
		var burst: float = 0.5 + 0.5 * sin(t * 95.0 + sin(t * 23.0) * 2.0)
		var env: float = clampf(t * 14.0, 0.0, 1.0) * pow(1.0 - t, 1.45) * (0.45 + 0.55 * burst)
		var noise: float = randf_range(-1.0, 1.0)
		lp = lerpf(lp, noise, 0.55 - t * 0.25)
		var crackle: float = (noise - lp) * 1.4
		out[i] = clampf(crackle * env * 0.55, -1.0, 1.0)
	return _pack_pcm16(out)


func _make_stage_tear(dur: float) -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var lp: float = 0.0
	var p1: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		var noise: float = randf_range(-1.0, 1.0)
		lp = lerpf(lp, noise, 0.45)
		var rip: float = (noise - lp) * pow(1.0 - t, 1.25) * 0.55
		p1 += TAU * lerpf(280.0, 72.0, t) / SAMPLE_RATE
		var seal_crack: float = sin(p1) * pow(1.0 - t, 1.8) * 0.45
		out[i] = clampf(rip + seal_crack, -1.0, 1.0)
	return _pack_pcm16(out)


func _make_thump(dur: float, f0: float, f1: float, amp: float) -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		phase += TAU * lerpf(f0, f1, sqrt(t)) / SAMPLE_RATE
		var env: float = pow(1.0 - t, 2.2)
		var grit: float = randf_range(-1.0, 1.0) * pow(1.0 - t, 5.0) * 0.45
		out[i] = clampf((sin(phase) * 0.8 + grit) * env * amp, -1.0, 1.0)
	return _pack_pcm16(out)


func _make_chime(dur: float, f0: float, f1: float, amp: float) -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var p0: float = 0.0
	var p1: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		p0 += TAU * f0 / SAMPLE_RATE
		p1 += TAU * f1 / SAMPLE_RATE
		var env: float = clampf(t * 20.0, 0.0, 1.0) * pow(1.0 - t, 1.8)
		out[i] = clampf((sin(p0) * 0.6 + sin(p1) * 0.4) * env * amp, -1.0, 1.0)
	return _pack_pcm16(out)


func _make_bell(dur: float, base: float, amp: float) -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var p1: float = 0.0
	var p2: float = 0.0
	var p3: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		p1 += TAU * base / SAMPLE_RATE
		p2 += TAU * (base * 1.498) / SAMPLE_RATE  # dissonant minor-5th / eerie overtone
		p3 += TAU * (base * 2.756) / SAMPLE_RATE
		var env: float = clampf(t * 35.0, 0.0, 1.0) * pow(1.0 - t, 1.6)
		var sig: float = sin(p1) * 0.55 + sin(p2) * 0.25 + sin(p3) * 0.20 * pow(1.0 - t, 2.0)
		out[i] = clampf(sig * env * amp, -1.0, 1.0)
	return _pack_pcm16(out)


func _make_chord(freqs: Array, dur: float) -> AudioStreamWAV:
	var n: int = int(SAMPLE_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var phases: Array[float] = []
	for _f in freqs:
		phases.append(0.0)
	for i in range(n):
		var t: float = float(i) / float(n)
		var env: float = clampf(t * 14.0, 0.0, 1.0) * pow(1.0 - t, 1.4)
		var s: float = 0.0
		for j in range(freqs.size()):
			var f: float = float(freqs[j])
			phases[j] += TAU * f / SAMPLE_RATE
			s += sin(phases[j]) / float(freqs.size())
		out[i] = clampf(s * env * 0.42, -1.0, 1.0)
	return _pack_pcm16(out)
