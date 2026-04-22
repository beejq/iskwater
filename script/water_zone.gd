extends StaticBody2D

var player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if player and Input.is_action_pressed("f"):
		player.drink()
		$AnimatedSprite2D.play("pump")
	elif Input.is_action_just_released("f"):
		$AnimatedSprite2D.stop()
		$AnimatedSprite2D.play("idle")

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		print("enter water zone")
		player = body

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		print("left water zone")
		player = null
