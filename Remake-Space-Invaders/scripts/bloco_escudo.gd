extends  Area2D
@export var textura_oceano: Texture2D 
@export var textura_espaco: Texture2D 
@export var textura_medieval : Texture2D 
@onready var sprite: Sprite2D = $sprite
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var som_dano: AudioStreamPlayer2D = $som_dano

func _ready() -> void:
	mudar_sprite() #chama assim que entra na cena 
func receber_dano(_dano: int = 1) -> void:
	if GameManager.tocar_som:
		som_dano.play() # toca 
	sprite.visible = false # esconde o escudo quando ele é destruído
	collision_shape_2d.set_deferred("disabled", true)# desativa a colisão para ele não bloquear mais tiros
func mudar_sprite(): 
	match GameManager.horda_atual : #pega a horda atual 
		1: 
			sprite.texture = textura_oceano
		2:
			sprite.texture = textura_medieval
		3: 
			sprite.texture = textura_espaco
func resetar_escudo() -> void:
	sprite.visible = true # mostra dnv o escudo quando a horda volta 
	collision_shape_2d.set_deferred("disabled", false) # volta o collision 
	mudar_sprite() # muda a sprite dnv
