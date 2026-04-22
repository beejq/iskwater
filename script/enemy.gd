extends CharacterBody2D

class_name SlimeEnemy

var speed = 50
var health = 100
var health_max = 100
var health_min = 0
var can_deal_damage = true

var dead = false
var player_in_area = false
var player
var player_inattack_zone = false

var can_take_damage = true
var taking_damage = false #//

@onready var slime = $coin_collectable
@export var itemRes: InvItem
@export var playerMoney: playerclass
@export var inv: Inv

func _ready():
	dead = false
	
func _physics_process(delta):
	deal_with_damage()
	
	if dead:
		$detection_area/CollisionShape2D.disabled = true
		return
	
	$detection_area/CollisionShape2D.disabled = false
	
	if taking_damage:
		return  # skip playing other animations
	
	if player_in_area:
		position += (player.position - position) / speed
		$AnimatedSprite2D.play("move")
	else:
		$AnimatedSprite2D.play("idle")

func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_area = true
		player = body


func _on_detection_area_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_area = false
		


func _on_hitbox_area_entered(area: Area2D) -> void:
	var damage
	if area.has_method("arrow_deal_damage"):
		damage = 20
		take_damage(damage)
		
		
func take_damage(damage):
	if dead:
		return
	
	health -= damage
	health = max(health, 0)
	
	taking_damage = true
	$AnimatedSprite2D.play("take_damage")

	# Timer to clear damage lock
	await get_tree().create_timer(0.4).timeout  # adjust time to match animation length
	taking_damage = false
	
	if health <= 0 and !dead:
		death()
		
func death():
	dead = true
	$AnimatedSprite2D.play("death")
	await get_tree().create_timer(1).timeout
	drop_slime()
	
	$AnimatedSprite2D.visible = false
	$hitbox/CollisionShape2D.disabled = true
	$CollisionShape2D.disabled = true
	$detection_area/CollisionShape2D.disabled = true
	
func drop_slime():
	slime.visible = true
	$coin_collect_area/CollisionShape2D.disabled = false
	coin_collect()
	
func coin_collect():
	await get_tree().create_timer(1.5).timeout
	inv = player.inv
	slime.visible = false
	inv.money = inv.money + itemRes.cost
	inv.update.emit()
	queue_free()


func _on_coin_collect_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player = body

func enemy():
	pass
	
func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player_inattack_zone = true

func _on_hitbox_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player_inattack_zone = false
		
func deal_with_damage():
	if player_inattack_zone and global.player_current_attack == true:
		if can_take_damage == true:
			health = health - 50
			health = max(health, 0)
			$take_damage_cd.start()
			can_take_damage = false
		if health <= 0 and !dead:
			death()

func _on_take_damage_cd_timeout() -> void:
	can_take_damage = true
