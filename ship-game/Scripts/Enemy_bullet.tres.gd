extends Area2D

@export var speed: float = 350.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Add to bullet group
	add_to_group("enemy_bullet")
	
	
	# Connect signals
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# Move bullet to the left (towards player)
	position.x -= speed * delta
	
	# Delete bullet when it moves off screen
	if position.x > get_viewport_rect().size.x + 100:
		queue_free()
	
func _on_body_entered(body: Node2D) -> void:
	# Check if hit player
	if body.is_in_group("player"):
		queue_free()

func _on_area_entered(_area: Area2D) -> void:
	queue_free()
