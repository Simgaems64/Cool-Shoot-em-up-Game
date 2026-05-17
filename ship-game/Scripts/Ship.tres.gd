extends CharacterBody2D

# Movement variables
@export var speed: float = 350.0

# Boundary settings
@export var use_screen_boundaries: bool = true
@export var boundary_margin: float = 0.0  # Extra padding from screen edges

# Shooting variables
@export var bullet_scene: PackedScene
@export var fire_rate: float = 0.25  # Time between shots in seconds

# Health variables
@export var max_health: int = 5
var current_health: int
var is_invincible: bool = false
@export var invincibility_duration: float = 1.0

# Parry variables
var is_parrying: bool = false
@onready var parry_hitbox: Area2D = $ParryHitbox  # Reference to punch hitbox

var can_shoot: bool = true
var is_dead: bool = false

# References for player sounds
@onready var shoot_sound: AudioStreamPlayer = $ShootSound
@onready var parry_sound: AudioStreamPlayer = $ParrySound
@onready var death_sound: AudioStreamPlayer = $DeathSound

func _ready() -> void:
	$"AnimatedSprite2D".play("default") 
	$ParryHitbox/ParryCol.disabled = true
	add_to_group("player")
	current_health = max_health
	
	# Connect area entered signals for enemy bullets
	if has_node("Hitbox"):
		$Hitbox.area_entered.connect(_on_hitbox_area_entered)
	else:
		push_error("Player needs a child Area2D node named 'HitBox' for collision detection!")
	
	# Connect parry hitbox signal
	if parry_hitbox:
		parry_hitbox.area_entered.connect(_on_parry_hitbox_area_entered)
		parry_hitbox.monitoring = false  # Disabled by default
	else:
		push_error("Player needs a child Area2D node named 'ParryHitbox'!")

func _physics_process(_delta: float) -> void:
	# Don't process anything if dead
	if is_dead:
		return

	# Get input direction
	var input_direction = Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	)
	
	# Normalize diagonal movement so speed is consistent in all 8 directions
	if input_direction.length() > 0:
		input_direction = input_direction.normalized()
	
	# Set velocity
	velocity = input_direction * speed
	
	# Move the character
	move_and_slide()
	
	 # Apply screen boundaries
	if use_screen_boundaries:
		clamp_to_screen()
	
	# Handle shooting
	if Input.is_action_pressed("Shoot") and can_shoot: # spacebar by default
		shoot()

	# Handle Parrying
	if Input.is_action_just_pressed("Punch"):
		start_parry()
		
func start_parry() -> void:
	if is_parrying:
		return
	
	is_parrying = true
	
	# Enable the parry hitbox
	if parry_hitbox:
		parry_hitbox.monitoring = true
		
	
	# play punch animation
	$"AnimatedSprite2D".play("punch")
	$ParryHitbox/ParryCol.disabled = false 
	await $"AnimatedSprite2D".animation_finished
	$"AnimatedSprite2D".play("default")
	$ParryHitbox/ParryCol.disabled = true
	
	print("parry active!")
	
	# Adjust duration to match animation length
	await get_tree().create_timer(0.01).timeout
	
	# Disable parry after animation
	is_parrying = false
	if parry_hitbox:
		parry_hitbox.monitoring = false
		
	print("parry ended!")
	
func _on_parry_hitbox_area_entered(area: Area2D) -> void:
	# Check if the bullet is parryable
	if area.is_in_group("parryable_bullet") and is_parrying:
		parry_bullet(area)
		
func parry_bullet(bullet: Area2D) -> void:
	print("Bullet parried!")
	
	# Play parry sound
	if parry_sound:
		parry_sound.play()

	hitstop(0.5)
	
	# Reverse bullet direction
	if bullet.has_method("reverse_direction"):
		bullet.reverse_direction()

func hitstop(duration) -> void:
	Engine.time_scale = 0.0
	await(get_tree().create_timer(duration, true, false, true).timeout)
	Engine.time_scale = 1.0

func shoot() -> void:
	if bullet_scene == null:
		push_error("Bullet scene not assigned!")
		return
		
	# Play shooting sound
	if shoot_sound:
		shoot_sound.play()
	
	# Instantiate bullet
	var bullet = bullet_scene.instantiate()
	
	# Set bullet position to player position
	bullet.position = global_position
	
	# Add bullet to the scene tree
	get_parent().add_child(bullet)
	
	# Start fire rate cooldown
	can_shoot = false
	await get_tree().create_timer(fire_rate).timeout
	can_shoot = true
	
func _on_hitbox_area_entered(area: Area2D) -> void:
	# Check if it's an enemy bullet or enemy
	if (area.is_in_group("enemy_bullet") or area.is_in_group("enemy")) and not is_invincible:
		take_damage(1)

func take_damage(amount: int) -> void:
	if is_invincible:
		return
	
	current_health -= amount
	print("Player health: ", current_health, "/", max_health)
	
	# Start invincibility period
	start_invincibility()
	
	# Visual feedback
	flash_invincibility()
	
	#Check if dead
	if current_health <= 0:
		die()
	
func start_invincibility() -> void:
		is_invincible = true
		await get_tree().create_timer(invincibility_duration).timeout
		is_invincible = false
		
func flash_invincibility() -> void:
	# Flash the sprite during invincibility
	var flash_count = int(invincibility_duration / 0.1)
		
	for i in range(flash_count):
		if not is_invincible:
			break
		
	# Toggle visibility for flashing effect
	for child in get_children():
		if child is Sprite2D or child is AnimatedSprite2D:
			child.modulate.a = 0.3
			await get_tree().create_timer(0.05).timeout
			if is_invincible:
				child.modulate.a = 1.0
				await get_tree().create_timer(0.05).timeout
	
 	# Ensure sprite is visible at the end
	for child in get_children():
		if child is Sprite2D or child is AnimatedSprite2D:
			child.modulate.a = 1.0
func die() -> void:
	is_dead = true
	
	# Play death sound
	if death_sound:
		death_sound.play()
	
	# Disable collision to prevent player from getting hurt
	$CollisionShape2D.disabled = true

	# Stop all movement
	velocity = Vector2.ZERO
	
	# Disable collision with hitbox
	if has_node("Hitbox"):
		$Hitbox.monitoring = false
		$Hitbox.monitorable = false
		
	# Disable parry hitbox
	if parry_hitbox:
		parry_hitbox.monitoring = false
		parry_hitbox.monitorable = false
	
	# Disable the collision shape
	if has_node("CollisionShape2D"):
		$CollisionShape2D.disabled = true
	
	# Remove from player group
	remove_from_group("player")

	# Play death explosion animation
	$"AnimatedSprite2D".play("death")
	await $"AnimatedSprite2D".animation_finished
	
	print("Player died!")
	
	queue_free()
	
func clamp_to_screen() -> void:
	var viewport_rect = get_viewport_rect()
	
	# Get the sprite size (assumes you have a Sprite2D or similar as a child)
	var sprite_size = Vector2.ZERO
	for child in get_children():
		if child is Sprite2D:
			sprite_size = child.texture.get_size() * child.scale
			break
		elif child is AnimatedSprite2D:
			sprite_size = child.sprite_frames.get_frame_texture(child.animation, child.frame).get_size() * child.scale
			break
	
	# Calculate boundaries with half sprite size as offset
	var half_sprite = sprite_size / 2.0
	
	position.x = clamp(
		position.x,
		boundary_margin + half_sprite.x,
		viewport_rect.size.x - boundary_margin - half_sprite.x
	)
	position.y = clamp(
		position.y,
		boundary_margin + half_sprite.y,
		viewport_rect.size.y - boundary_margin - half_sprite.y
	)
