extends StaticBody2D

@export var cookedpagpag: InvItem
var player = null

func _process(delta):
	if player and Input.is_action_just_pressed("f"):
		player.cook(cookedpagpag)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		print("player entered cook zone")
		player = body

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		print("player exited cook zone")
		player = null
