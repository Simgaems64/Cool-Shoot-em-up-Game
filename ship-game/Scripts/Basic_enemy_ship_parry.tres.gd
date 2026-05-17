extends Area2D

# Movement variables
@export var initial_speed: float = 500.0
@export var deceleration: float = 300.0
@export var max_retreat_speed: float = 400.0
@export var acceleration: float = 400.0

# Health variables
@export var max_health: int = 3
var current_health: int

# Shooting variables
@export var enemy_bullet_parryable_scene: PackedScene

var velocity: Vector2 = Vector2.ZERO
var has_shot: bool = false

enum State { ENTERING, STOPPED, RETREATING }
var current_state: State = State.ENTERING


func _ready() -> void:
	# Add enemy to group
	add_to_group("enemy")
	
	# Initialize health
	current_health = max_health
	
	# Set initial velocity (moving left)
	velocity = Vector2(-initial_speed, 0)
	
	# Connect collision signals
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	match current_state:
		State.ENTERING:
			handle_entering(delta)
		State.STOPPED:
			handle_stopped()
		State.RETREATING:
			handle_retreating(delta)

	# Move the enemy
	position += velocity * delta

	# Delete if off screen
	if position.x < -100 or position.x > get_viewport_rect().size.x + 100:
		queue_free()

func handle_entering(delta: float) -> void:
	# Apply deceleration
	if velocity.length() > 0:
		var decel_amount = deceleration * delta
		if velocity.length() <= decel_amount:
			velocity = Vector2.ZERO
			current_state = State.STOPPED
		else:
			velocity = velocity.move_toward(Vector2.ZERO, decel_amount)

func handle_stopped() -> void:
	# Shoot once when stopped
	if not has_shot:
		shoot()
		has_shot = true
		# Wait a brief moment before retreating
		await get_tree().create_timer(0.3).timeout
		current_state = State.RETREATING

func handle_retreating(delta: float) -> void:
	# Smoothly accelerate to the right
	var target_velocity = Vector2(-max_retreat_speed,0) # Changed to have them charge towards player
	# instead of retreating by giving max_retreat_speed a negative value
	
	# Accelerate toward target speed
	if velocity.length() < max_retreat_speed:
		velocity = velocity.move_toward(target_velocity, acceleration * delta)

func shoot() -> void:
	if enemy_bullet_parryable_scene == null:
		push_error("Enemy bullet scene not assigned!")
		return
	
	# Instantiate parryable bullet
	var bullet = enemy_bullet_parryable_scene .instantiate()
	
	# Set bullet position to enemy position
	bullet.position = global_position
	
	# Add bullet to the scene tree
	get_parent().add_child(bullet)

func _on_area_entered(area: Area2D) -> void:
	# Check if it's a player bullet
	if area.is_in_group("bullet"):
		print("enemy hit with bullet!")
		take_damage(1)

func take_damage(amount: int) -> void:
	current_health -= amount
	
	# Visual feedback
	flash_white()
	
	# Check if dead
	if current_health <= 0:
		die()

func flash_white() -> void:
	for child in get_children():
		if child is AnimatedSprite2D:
			child.modulate = Color(1, 0, 0, 1)
			await get_tree().create_timer(0.1).timeout
			child.modulate = Color(1, 1, 1, 1)
			break

func die() -> void:
	# Play death sound
	sound_manager.play_explosion(global_position)
	
	# Disable collision to prevent player from getting hurt
	$CollisionShape2D.disabled = true
	
	# Stop all movement
	velocity = Vector2.ZERO
	current_state = State.STOPPED # Prevent movement logic from running

	remove_from_group("enemy")

	# Play death explosion animation
	$"AnimatedSprite2D".play("death")
	await $"AnimatedSprite2D".animation_finished
	
	queue_free()
