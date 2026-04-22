extends StaticBody2D

@export var scrap: InvItem
var player = null

func _process(delta):
	if player and Input.is_action_just_pressed("f"):
		player.sell(scrap)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		print("player is selling")
		player = body
			

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		print("player has exited selling")
		player = null
