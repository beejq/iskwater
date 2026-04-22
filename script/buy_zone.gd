extends StaticBody2D

@export var sting: InvItem
var player = null

func _process(delta):
	if player and Input.is_action_just_pressed("f"):
		player.buy(sting)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		print("player entered sell zone")
		player = body

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		print("player exited sell zone")
		player = null
