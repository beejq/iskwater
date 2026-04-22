extends Control

@onready var score_label = $ScoreLabel

func _ready():
	$FinalScoreLabel.text = "Score: " + str(GameState.final_score)

func _on_play_again_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/world_try.tscn")

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/main_menu-real.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_real_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/1st-level.tscn")

func set_final_score(score):
	score_label.text = "Score: " + str(score)
