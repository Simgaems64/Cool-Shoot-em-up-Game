extends Node

# Preload sounds
var death_sound = preload("res://Assets/Sound Effects/explosion sfx.mp3")
var shoot_sound = preload("res://Assets/Sound Effects/Shoot sfx.mp3")
var parry_sound =  preload("res://Assets/Sound Effects/parry sfx.mp3")

func play_sound(sound: AudioStream, position: Vector2 = Vector2.ZERO) -> void:
	var player = AudioStreamPlayer2D.new()
	player.stream = sound
	player.global_position = position
	add_child(player)
	player.play()
	
	# Auto delete upon completion
	await player.finished
	player.queue_free()
	
func play_explosion(position: Vector2) -> void:
	play_sound(death_sound, position)

func play_shoot(position: Vector2) -> void:
	play_sound(shoot_sound, position)

func play_parry(position: Vector2) -> void:
	play_sound(parry_sound, position)
