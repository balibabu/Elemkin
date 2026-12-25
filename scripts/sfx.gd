extends Node

const DIR := "res://sfx/"
const NAMES := ["tap", "buy", "sell", "merge", "hit", "hurt", "death", "heal", "win", "lose", "egg", "whoosh", "boss"]
const POOL := 12
const MIN_GAP_MSEC := 45
const SETTINGS_PATH := "user://settings.cfg"

var streams := {}
var pool: Array[AudioStreamPlayer] = []
var last := {}
var music: AudioStreamPlayer
var music_on := true
var sfx_on := true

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
	_load_settings()
	music.stream_paused = not music_on

func set_music(on: bool) -> void:
	music_on = on
	music.stream_paused = not on
	_save_settings()

func set_sfx(on: bool) -> void:
	sfx_on = on
	_save_settings()

func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		music_on = cfg.get_value("sound", "music", true)
		sfx_on = cfg.get_value("sound", "sfx", true)

func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("sound", "music", music_on)
	cfg.set_value("sound", "sfx", sfx_on)
	cfg.save(SETTINGS_PATH)

func play(name: String, volume_db := 0.0) -> void:
	if not sfx_on or not streams.has(name):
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
