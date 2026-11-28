extends Control

var muted := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$PlayButton.pressed.connect(_on_play_pressed)
	$MuteButton.pressed.connect(_on_mute_pressed)
	$MuteButton.focus_mode = Control.FOCUS_NONE
	$VolumeSlider.value_changed.connect(_on_volume_changed)
	_update_volume()

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://main.tscn")

func _on_mute_pressed() -> void:
	muted = not muted
	$MuteButton.text = "Unmute" if muted else "Mute"
	_update_volume()
	
func _on_volume_changed(value: float) -> void:
	if muted and value > 0:
		muted = false
		$MuteButton.text = "Mute"
	_update_volume()
	
func _update_volume() -> void:
	var v = $VolumeSlider.value
	if muted or v <= 0.0:
		$VideoStreamPlayer.volume = 0
	else:
		$VideoStreamPlayer.volume_db = linear_to_db(v)
