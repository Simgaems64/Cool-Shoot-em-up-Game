extends Area2D

@export var speed: float = 350.0
var direction: Vector2 = Vector2.LEFT
var was_parried: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Add to groups
	add_to_group("enemy_bullet")
	add_to_group("parryable_bullet")
	
	
	# Connect signals
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# Move bullet to the left (towards player)
	position += direction * speed * delta
	
	# Delete bullet when it moves off screen
	if position.x > get_viewport_rect().size.x + 100:
		queue_free()
	
func reverse_direction() -> void:
	# Reverse the bullet's direction
	direction = -direction * 5
	was_parried = true
	
	# Visual change to indicate it was parried
	change_to_parried_state()
	
	# Remove from enemy bullet group and add to player bullet group
	remove_from_group("enemy_bullet")
	remove_from_group("parryable_bullet")
	add_to_group("bullet") # Now acts as a player bullet
	
func change_to_parried_state() -> void:
	# Change color to indicate the bullet was parried
	for child in get_children():
		if child is Sprite2D:
			child.modulate = Color(1.5,0.5,0,1)
			break
	
func _on_body_entered(body: Node2D) -> void:
	if was_parried:
		# If it was parried, can hurt enemies
		if body.is_in_group("enemy"):
			queue_free()
	# Before getting parried, can hurt player
	else:
		if body.is_in_group("player"):
			queue_free()

func _on_area_entered(area: Area2D) -> void:
	if was_parried:
		# If it was parried, can destroy enemies
		if area.is_in_group("enemy"):
			print("Parried bullet hit enemy!")
			if area.has_method("take_damage"):
				area.take_damage(3)
			queue_free()
	else:
		if area.is_in_group("player"):
			# Before parry, just destroy on contact
			queue_free()
