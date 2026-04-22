extends Control

@onready var money_text: Label = $Panel/Label
@onready var coin_visual: Sprite2D = $Panel/Sprite2D
@export var player_currency: playerclass
@export var invMoney: Inv

signal update

var is_open = false

func _ready():
	close()
	if player_currency:
		invMoney = player_currency.inv
	update_coins()

func _process(delta):
	update_coins()
	if Input.is_action_just_pressed("i"):
		if is_open:
			close()
		else:
			open()
func open():
	visible = true
	is_open = true
	
func close():
	visible = false
	is_open = false
	
func update_coins():
	if invMoney:
		money_text.text = str(invMoney.money)
	#else:
		#print("Warning: invMoney is not assigned!")
	#if player_currency:
		#money_text.text = str(invMoney.money)
