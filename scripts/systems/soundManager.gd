extends Node

func play_sound(stream: AudioStream):
	var player = AudioStreamPlayer.new()
	add_child(player)
	player.stream = stream
	player.play()
	# This automatically deletes the player when the sound ends
	player.finished.connect(player.queue_free)
