extends Control

func _ready():
	var player = get_node("/root/1st-level/player") # path to your player

func _on_survival_time_updated(time):
	$ScoreLabel.text = "Survival Time: " + str(int(time))
