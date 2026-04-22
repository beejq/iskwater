extends Control

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_start_tutorial_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/world_try.tscn")

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/1st-level.tscn")
