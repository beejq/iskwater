extends Node2D

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is playerclass:
		print("body exiting")
		body.reset_inventory()
		get_tree().change_scene_to_file("res://scene/main_menu-real.tscn")
