extends Node

const GAME := preload("res://scenes/main/main.tscn")
const SIGH := preload("res://assets/intro/sigh.png")
const MIRROR := preload("res://assets/intro/mirror.png")
const THOUGHT_ONE := "Да уж. Ну и ебало у тебя......."
const THOUGHT_TWO := "Делать нехуй, пойду пошароёблюсь...."
var settings_path := "user://music.cfg"
const FRAME_SIZE := Vector2(640, 360)
const MIRROR_VIEW := Rect2(76, 7, 480, 270)
const FPS := 10.0
const CLIP := 30 / FPS
const FIRST := 3.1
const SECOND := FIRST + CLIP
const LAST := SECOND + 3.5
const END := LAST + CLIP
const FADE := 0.35

var seconds := 0.0
var playing_intro := true
var frame := AtlasTexture.new()
@onready var music: AudioStreamPlayer = $Music
@onready var toggle: Button = $Overlay/MusicToggle
@onready var caption: Label = $Overlay/Film/Caption
@onready var curtain: ColorRect = $Overlay/Curtain

func _ready() -> void:
	var prefs := ConfigFile.new()
	if prefs.load(settings_path) == OK:
		toggle.button_pressed = prefs.get_value("audio", "enabled", true)
	toggle.toggled.connect(_change_music)
	_refresh_music()
	frame.filter_clip = true
	$Overlay/Film/Picture.texture = frame
	_render_intro()

func _refresh_music() -> void:
	toggle.text = "[N] МУЗЫКА " + ("ВКЛ" if toggle.button_pressed else "ВЫКЛ")
	if not music.playing and toggle.button_pressed:
		music.play()
	music.stream_paused = not toggle.button_pressed

func _change_music(enabled: bool) -> void:
	_refresh_music()
	var prefs := ConfigFile.new()
	prefs.set_value("audio", "enabled", enabled)
	if prefs.save(settings_path) != OK:
		push_warning("Cannot save music preference")

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_music", false, true):
		toggle.button_pressed = not toggle.button_pressed
		get_viewport().set_input_as_handled()
	elif playing_intro and event.is_action_pressed("cancel"):
		get_viewport().set_input_as_handled()
		_start_game()

func _process(delta: float) -> void:
	seconds += delta
	if seconds >= END + FADE:
		_start_game()
	else:
		_render_intro()

func _render_intro() -> void:
	var second := seconds >= SECOND
	var start := LAST if second else FIRST
	var index := clampi(floori((seconds - start) * FPS), 0, 29)
	frame.atlas = MIRROR if second else SIGH
	var origin := Vector2(index % 6, floori(index / 6.0)) * FRAME_SIZE
	frame.region = Rect2(origin + MIRROR_VIEW.position, MIRROR_VIEW.size)
	caption.text = THOUGHT_TWO if second else THOUGHT_ONE
	caption.visible = seconds < start
	$Overlay/Film/Shade.visible = caption.visible
	curtain.color.a = clampf((seconds - END) / FADE, 0.0, 1.0)

func _start_game() -> void:
	if not playing_intro:
		return
	playing_intro = false
	set_process(false)
	$Overlay/Film.hide()
	curtain.color.a = 1.0
	var game := GAME.instantiate()
	add_child(game)
	game.start_at_mirror()
	toggle.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_KEEP_SIZE, 24)
	create_tween().tween_property(curtain, "color:a", 0.0, 0.45)
