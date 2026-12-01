extends Area2D


enum Tipo { TIRO_FORTE, TIRO_DUPLO, VELOCIDADE }

@export var tipo:= Tipo.TIRO_FORTE
@export var velocidade_queda:= 150.0

@export_group("Os Sprites")
@export var textura_tiro_forte: Texture2D
@export var textura_tiro_duplo: Texture2D
@export var textura_velocidade: Texture2D

@onready var sprite:= $Sprite2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	mudar_sprite()

func mudar_sprite() -> void:
	match tipo:
		Tipo.TIRO_FORTE:
				sprite.texture = textura_tiro_forte
		Tipo.TIRO_DUPLO:
				sprite.texture = textura_tiro_duplo
		Tipo.VELOCIDADE:
				sprite.texture = textura_velocidade

func _physics_process(delta: float) -> void:
	position.y += velocidade_queda * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.ativar_powerup(tipo)
		queue_free()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
