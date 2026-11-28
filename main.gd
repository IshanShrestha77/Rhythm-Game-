extends Node2D

var notes = [[], [], [], []]
var score := 0
var song_length_beats := 80
var is_over := false


func _ready() -> void:
	var beat := 2.0
	while beat < song_length_beats:
		var lane = randi() % 4
		notes[lane].append(beat)
		beat += [0.5, 1.0, 1.0, 1.5].pick_random()


	$PauseButton.process_mode = Node.PROCESS_MODE_ALWAYS
	$PauseButton.focus_mode = Control.FOCUS_NONE
	$PauseButton.pressed.connect(_toggle_pause)
	
	#Restart Button
	$RestartButton.hide()
	$RestartButton.focus_mode = Control.FOCUS_NONE
	$RestartButton.pressed.connect(func(): get_tree().change_scene_to_file("res://menu.tscn"))
	
	$MenuButton.hide()
	$MenuButton.focus_mode = Control.FOCUS_NONE
	$MenuButton.pressed.connect(func(): get_tree().change_scene_to_file("res://menu.tscn"))
	
	$Conductor.finished.connect(_on_song_finished)


func _toggle_pause() -> void:
	if is_over:
		return
	var p = not get_tree().paused
	get_tree().paused = p
	$Conductor.stream_paused = p
	$PauseButton.text = "Resume" if p else "Pause"


func _on_song_finished() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://menu.tscn")


func _process(delta: float) -> void:
	queue_redraw()
	if is_over:
		return


	for i in 4:
		var lane = notes[i]
		while not lane.is_empty():
			var note = lane[0]
			if note < $Conductor.beat - 0.5:
				lane.pop_front()
			else:
				break


func _draw() -> void:
	for i in 5:
		var start = Vector2(100 * i + 200, 0)
		var end = Vector2(100 * i + 200, 720)
		draw_line(start, end, Color.WHITE)
		if i < 4:
			var label_pos = Vector2(100 * (i + 0.5) + 200, 620 + 30)
			draw_string(ThemeDB.fallback_font, label_pos, str(i + 1), HORIZONTAL_ALIGNMENT_CENTER)

	draw_line(Vector2(200, 620), Vector2(600, 620), Color.WHITE)

	for i in 4:
		for note in notes[i]:
			var y = 620 + 100 * ($Conductor.beat - note)
			draw_line(Vector2(100 * i + 200, y), Vector2(100 * (i + 1) + 200, y), Color.WHITE, 5)

	draw_string(ThemeDB.fallback_font, Vector2(60, 60), "Score: " + str(score))

	if is_over:
		draw_string(ThemeDB.fallback_font, Vector2(700, 300), "GAME OVER", HORIZONTAL_ALIGNMENT_LEFT, -1, 48, Color.RED)


func _input(event: InputEvent) -> void:
	if is_over or get_tree().paused:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_1, KEY_KP_1:
				_handle_lane_press(0)
			KEY_2, KEY_KP_2:
				_handle_lane_press(1)
			KEY_3, KEY_KP_3:
				_handle_lane_press(2)
			KEY_4, KEY_KP_4:
				_handle_lane_press(3)


func _handle_lane_press(lane: int) -> void:
	var lane_notes = notes[lane]


	if lane_notes.is_empty():
		_game_over()
		return

	var note = lane_notes[0]
	if abs($Conductor.beat - note) < 0.5:
		lane_notes.pop_front()
		score += 1
	else:
		_game_over() 


func _game_over() -> void:
	is_over = true
	$Conductor.stream_paused = true
	$Conductor.set_process(false)  
	await get_tree().create_timer(2.0).timeout
	get_tree().change_scene_to_file("res://menu.tscn")
