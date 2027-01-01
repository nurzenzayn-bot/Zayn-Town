extends Node
class_name SfxPlayer

## Generator efek suara prosedural ringan (PCM 16-bit) untuk klik bangun, putar, upgrade, hapus, & error.

var enabled: bool = true
var _player: AudioStreamPlayer = null
var _sounds: Dictionary = {}

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.volume_db = -6.0
	add_child(_player)
	_sounds["build"] = _make_tone(340.0, 620.0, 0.11, 0.35)
	_sounds["rotate"] = _make_tone(520.0, 680.0, 0.06, 0.22)
	_sounds["upgrade"] = _make_tone(440.0, 880.0, 0.16, 0.35)
	_sounds["erase"] = _make_tone(280.0, 140.0, 0.10, 0.30)
	_sounds["error"] = _make_tone(190.0, 150.0, 0.12, 0.28)

func play_sfx(key: String) -> void:
	if not enabled or _player == null or not _sounds.has(key):
		return
	_player.stream = _sounds[key]
	_player.play()

func _make_tone(freq_start: float, freq_end: float, dur: float, amp: float) -> AudioStreamWAV:
	var rate := 22050
	var count := int(rate * dur)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(maxi(1, count - 1))
		var freq := lerpf(freq_start, freq_end, t)
		var env := sin(t * PI)
		phase += TAU * freq / float(rate)
		var sample := int(clampf(sin(phase) * env * amp, -1.0, 1.0) * 32767.0)
		data[i * 2] = sample & 0xFF
		data[i * 2 + 1] = (sample >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav
