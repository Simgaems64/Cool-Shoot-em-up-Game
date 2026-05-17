extends Area2D

@export var speed: float = 500.0

func _ready() -> void:
	# Add to bullet group
	add_to_group("bullet")
	
	# Connect to detect when bullet hits something
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	# Move bullet forward
	position.x += speed * delta
	
	# Delete bullet when it goes off screen
	if position.x < -100:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	# Handle collision with enemies/obstacles
	queue_free()

func _on_area_entered(area: Area2D) -> void:
	# Handle collision with enemy areas
	queue_free()
