extends Node

const DIR := "res://sfx/"
const NAMES := ["tap", "buy", "sell", "merge", "hit", "hurt", "death", "heal", "surge", "win", "lose", "egg", "whoosh", "boss"]
const POOL := 12
const MIN_GAP_MSEC := 45

var streams := {}
var pool: Array[AudioStreamPlayer] = []
var last := {}
var music: AudioStreamPlayer

func _ready() -> void:
	for n in NAMES:
		streams[n] = load(DIR + n + ".wav")
	for i in POOL:
		var p := AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)
	music = AudioStreamPlayer.new()
	add_child(music)
	var m: AudioStreamWAV = load(DIR + "music_theme.wav")
	if m != null:
		m.loop_mode = AudioStreamWAV.LOOP_FORWARD
		m.loop_begin = 0
		m.loop_end = floori(m.data.size() / 2.0)
		music.stream = m
		music.volume_db = -14.0
		music.play()

func play(name: String, volume_db := 0.0) -> void:
	if not streams.has(name):
		return
	var now := Time.get_ticks_msec()
	if now - int(last.get(name, -1000)) < MIN_GAP_MSEC:
		return
	last[name] = now
	for p in pool:
		if not p.playing:
			p.stream = streams[name]
			p.volume_db = volume_db
			p.play()
			return
	var p: AudioStreamPlayer = pool[0]
	p.stop()
	p.stream = streams[name]
	p.volume_db = volume_db
	p.play()
