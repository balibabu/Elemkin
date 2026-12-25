extends Node

const DIR := "res://sfx/"
const NAMES := ["tap", "buy", "sell", "merge", "hit", "hurt", "death", "win", "lose", "egg", "whoosh", "boss"]
const POOL := 12
const MIN_GAP_MSEC := 45
const SETTINGS_PATH := "user://settings.cfg"
const MUSIC := ["meadow", "bounce", "drive"]
const MUSIC_DB := -14.0
const FADE_DB := 30.0
const FADE := 3.0

var streams := {}
var pool: Array[AudioStreamPlayer] = []
var last := {}
var music: Array[AudioStreamPlayer] = []
var music_on := true
var sfx_on := true
var track := 0
var active := 0
var switch_at := 0.0
var fading := false

func _ready() -> void:
	for n in NAMES:
		streams[n] = load(DIR + n + ".wav")
	for i in POOL:
		var p := AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)
	for i in 2:
		var m := AudioStreamPlayer.new()
		add_child(m)
		music.append(m)
	_load_settings()
	_start_track(0)
	for m in music:
		m.stream_paused = not music_on

func _process(_delta: float) -> void:
	if fading or not music_on or music[active].stream == null:
		return
	if music[active].get_playback_position() >= switch_at:
		_crossfade()

func _start_track(i: int) -> void:
	track = i
	var p := music[active]
	p.stream = load(DIR + "music_" + MUSIC[i] + ".wav")
	p.volume_db = MUSIC_DB
	p.play()
	switch_at = p.stream.get_length() - FADE

func _crossfade() -> void:
	fading = true
	var next := (track + 1) % MUSIC.size()
	var incoming := music[1 - active]
	var outgoing := music[active]
	incoming.stream = load(DIR + "music_" + MUSIC[next] + ".wav")
	incoming.volume_db = MUSIC_DB - FADE_DB
	incoming.play()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(incoming, "volume_db", MUSIC_DB, FADE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(outgoing, "volume_db", MUSIC_DB - FADE_DB, FADE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(_finish_fade.bind(outgoing))
	active = 1 - active
	track = next
	switch_at = incoming.stream.get_length() - FADE

func _finish_fade(p: AudioStreamPlayer) -> void:
	p.stop()
	fading = false

func set_music(on: bool) -> void:
	music_on = on
	for m in music:
		m.stream_paused = not on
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
