extends Node2D

# Enemy scenes
@export var Basic_enemy_ship_scene: PackedScene
@export var Basic_enemy_ship_parry_scene: PackedScene

# Wave settings
@export var delay_between_waves: float = 1.0
@export var spawn_delay: float = 0.3  # Delay between individual enemy spawns

var current_wave: int = 0
var active_enemies: Array = []
var is_spawning: bool = false
var waiting_for_next_wave: bool = false

# Enemy type enum for cleaner wave definitions
enum EnemyType { BASIC, PARRY }

var waves: Array = []

func _ready() -> void:
	setup_waves()
	start_next_wave()

func setup_waves() -> void:
	# Wave 1: 2 basic enemies (top and bottom) + 1 parry enemy (middle)
	waves.append([
		{"type": EnemyType.BASIC, "pos": Vector2(1200,100)},
		{"type": EnemyType.PARRY, "pos": Vector2(1200,300)},
		{"type": EnemyType.BASIC, "pos": Vector2(1200,500)},
	])
	
	# Wave 2: Similar to wave 1, but has two parry enemies and one basic enemy
	waves.append([
		{"type": EnemyType.PARRY, "pos": Vector2(1200,100)},
		{"type": EnemyType.BASIC, "pos": Vector2(1200,300)},
		{"type": EnemyType.PARRY, "pos": Vector2(1200,500)},
	])
	
	# Wave 3: Two parry enemies on top and bottom
	waves.append([
		{"type": EnemyType.PARRY, "pos": Vector2(1200,200)},
		{"type": EnemyType.PARRY, "pos": Vector2(1200,400)},
	])
	
	# Wave 4: V formation
	waves.append([
		{"type": EnemyType.PARRY, "pos": Vector2(1200,100)},
		{"type": EnemyType.PARRY, "pos": Vector2(1100,200)},
		{"type": EnemyType.BASIC, "pos": Vector2(1000,300)},
		{"type": EnemyType.PARRY, "pos": Vector2(1100,400)},
		{"type": EnemyType.PARRY, "pos": Vector2(1200,500)},
	])
	
	# Wave 5: V formation
	waves.append([
		{"type": EnemyType.BASIC, "pos": Vector2(1200,100)},
		{"type": EnemyType.PARRY, "pos": Vector2(1100,200)},
		{"type": EnemyType.BASIC, "pos": Vector2(1000,300)},
		{"type": EnemyType.PARRY, "pos": Vector2(1100,400)},
		{"type": EnemyType.BASIC, "pos": Vector2(1200,500)},
	])
 

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	# Check if all enemies in current wave are destroyed
	if not is_spawning and not waiting_for_next_wave and active_enemies.size() > 0:
		# Clean up destroyed enemies
		active_enemies = active_enemies.filter(func(enemy): return is_instance_valid(enemy))
		
		# Start next wave when all enemies are gone
		if active_enemies.size() == 0:
			waiting_for_next_wave = true
			await get_tree().create_timer(delay_between_waves).timeout
			waiting_for_next_wave = false
			start_next_wave()

func start_next_wave() -> void:
	if current_wave >= waves.size():
		print("All waves completed!")
		# You can loop waves, show victory screen, etc.
		# current_wave = 0  # Uncomment to loop waves
		return
	
	is_spawning = true
	print("Starting wave ", current_wave + 1, " of ", waves.size())
	
	await spawn_wave(waves[current_wave])
	current_wave += 1
	
	is_spawning = false
	
func spawn_wave(wave_data: Array) -> void:
	active_enemies.clear()
	
	for enemy_data in wave_data:
		var enemy_scene = get_enemy_scene(enemy_data["type"])
		spawn_enemy(enemy_scene, enemy_data["pos"])
		
		# Small delay between spawns
		await get_tree().create_timer(spawn_delay).timeout

func get_enemy_scene(enemy_type: EnemyType) -> PackedScene:
	match enemy_type:
		EnemyType.BASIC:
			return Basic_enemy_ship_scene
		EnemyType.PARRY:
			return Basic_enemy_ship_parry_scene
		_:
			push_error("Unknown enemy type!")
			return null

func spawn_enemy(enemy_scene: PackedScene, spawn_position: Vector2) -> void:
	if enemy_scene == null:
		push_error("Enemy scene not assigned!")
		return
	
	var enemy = enemy_scene.instantiate()
	enemy.position = spawn_position
	
	# Add to scene
	add_child(enemy)
	active_enemies.append(enemy)
	
func on_all_waves_completed() -> void:
	# Handle victory condition
	print("Victory! All waves have been completed!")
