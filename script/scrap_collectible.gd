extends StaticBody2D

class_name scrap

@export var item: InvItem
var player = null
var state = "scrap"
var player_in_area = false;

func _ready():
	if state == "no scrap":
		print("Timer started")
		$respawn_timer.start()
		
func _process(delta):
	if state == "no scrap":
		$AnimatedSprite2D.play("no scrap")
	if state == "scrap":
		$AnimatedSprite2D.play("scrap")
		if player and Input.is_action_just_pressed("f"):
			print("interacted")
			player.collect(item)
			state = "no scrap"
			$respawn_timer.start()


func _on_interactable_area_body_entered(body: Node2D) -> void:
	if body.has_method("collect"):
		print("player in stick area")
		player = body

func _on_interactable_area_body_exited(body: Node2D) -> void:
	if body.has_method("collect"):
		print("player left in stick area")
		player = null
		
func _on_respawn_timer_timeout() -> void:
	print("timer finished")
	if state == "no scrap":
		state = "scrap"
