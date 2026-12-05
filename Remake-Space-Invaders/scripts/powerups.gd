extends Area2D


enum Tipo { TIRO_FORTE, TIRO_DUPLO, VELOCIDADE, INVUNERAVEL } # os tipos de powerups 

@export var tipo:= Tipo.TIRO_FORTE 
@export var velocidade_queda:= 150.0
@onready var som_powerup: AudioStreamPlayer2D = $som_powerup

@export_group("Os Sprites")
@export var textura_tiro_forte: Texture2D
@export var textura_tiro_duplo: Texture2D
@export var textura_velocidade: Texture2D
@export var textura_invuneravel: Texture2D
@onready var sprite:= $Sprite2D

func _ready() -> void:
	mudar_sprite() # muda quando entra an cena 

func mudar_sprite() -> void: # muda conforme o numero no enum de tipo 
	match tipo:
		Tipo.TIRO_FORTE:
				sprite.texture = textura_tiro_forte
		Tipo.TIRO_DUPLO:
				sprite.texture = textura_tiro_duplo
		Tipo.VELOCIDADE:
				sprite.texture = textura_velocidade
		Tipo.INVUNERAVEL:
				sprite.texture = textura_invuneravel
func _physics_process(delta: float) -> void:
	position.y += velocidade_queda * delta #faz o item descer 

func _on_body_entered(body: Node2D) -> void: #se esbarrar com o player passa o tipo dele e se apaga 
	if body.is_in_group("player"):
		body.ativar_powerup(tipo)
		som_powerup.play()
		queue_free()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void: # quando sair da tela se apaga 
	queue_free()
