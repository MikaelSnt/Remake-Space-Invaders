extends  Area2D
@export var textura_oceano: Texture2D 
@export var textura_espaco: Texture2D 
@onready var sprite: Sprite2D = $sprite
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	mudar_sprite()
func receber_dano(_dano: int = 1) -> void:
	sprite.visible = false
	collision_shape_2d.set_deferred("disabled", true)
func mudar_sprite():
	if GameManager.horda_atual == 3:
		sprite.texture = textura_espaco
	elif textura_oceano:
		sprite.texture = textura_oceano
func resetar_escudo() -> void:
	sprite.visible = true
	collision_shape_2d.set_deferred("disabled", false)
	mudar_sprite()
