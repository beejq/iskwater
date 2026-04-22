extends StaticBody2D

@export var pagpag: InvItem
@onready var bubble_sprite = $BubbleSprite # <- your bubble sprite node here
@export var bubble_ready: Texture2D
@export var bubble_cooldown: Texture2D

var player = null
var can_collect = true
var collect_cooldown = 30.0 # Cooldown in seconds

var collect_timer := Timer.new()

func _ready():
	# Set up the timer
	collect_timer.one_shot = true
	collect_timer.wait_time = collect_cooldown
	add_child(collect_timer)
	collect_timer.connect("timeout", Callable(self, "_on_collect_timer_timeout"))
	
	# Set initial bubble to ready
	if bubble_sprite:
		bubble_sprite.texture = bubble_ready

func _process(delta):
	if player and Input.is_action_just_pressed("f") and can_collect:
		player.collect(pagpag)
		can_collect = false
		if bubble_sprite:
			bubble_sprite.texture = bubble_cooldown # Change bubble to cooldown
		collect_timer.start()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		print("player entered food zone")
		player = body

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		print("player exited food zone")
		player = null

func _on_collect_timer_timeout():
	can_collect = true
	if bubble_sprite:
		bubble_sprite.texture = bubble_ready # Change bubble back to ready
