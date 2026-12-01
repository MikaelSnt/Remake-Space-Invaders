extends Area2D
class_name Inimigo_base #Criando uma class base 

@export_group("Atributos")
@export var vida := 1
@export var pontos := 1
@export_range(0.0, 1.0) var chance_drop:= 0.12 

@export_group("Movimentação") #para ficar bonitinho quando a gente for mexer 
@export var velocidade := 80.0
@export var tempo_para_virar:= 2.0 # Segundos andando para um lado antes de voltar
@export var descida:= 20. # Quanto desce quando ele voltar  
@export var direcao:= 1 # 1 = direita, -1 = esquerda

#Referencias 
@onready var animation_player: AnimationPlayer = $AnimationPlayer
var powerups_cena := "res://prefabs/powerups.tscn"

var cronometro:= 0.0 # em float pq da para contar melhor 
var encostou_direita: bool = false
var encostou_esquerda: bool = false
func _ready() -> void:
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)
func receber_dano(dano: int) -> void:
	vida -= dano
	if vida <= 0:
		morrer()
func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("limite_invasao"):
		GameManager.game_over()
	if area.is_in_group("escudos"):
		area.receber_dano(1)
	if area.is_in_group("parede_direita"):
		encostou_direita = true
	elif area.is_in_group("parede_esquerda"):
		encostou_esquerda = true
func _on_area_exited(area: Area2D) -> void:
	if area.is_in_group("parede_direita"):
		encostou_direita = false
	elif area.is_in_group("parede_esquerda"):
		encostou_esquerda = false
		
func atirando():
	animation_player.play("preparando_tiro")
	await animation_player.animation_finished
	animation_player.queue("idle")

func tentar_dropar_powerup() -> void:
	if randf() <= chance_drop:
		var cena_powerups := load(powerups_cena)
		var item = cena_powerups.instantiate()
		item.tipo = randi() % 3 # Sorteia 
		item.global_position = global_position
		get_tree().current_scene.call_deferred("add_child", item)

func morrer() -> void:
	GameManager.adicionar_pontos(pontos)
	tentar_dropar_powerup()
	var tween := create_tween() #Fazer piscar por script pq tem uma ruma e ia ser mt trabalho 
	tween.tween_property(self, "modulate", Color.RED, 0.06)
	tween.tween_property(self, "modulate", Color.WHITE, 0.06)
	tween.tween_property(self, "modulate", Color.RED, 0.06)
	tween.tween_property(self, "modulate", Color.WHITE, 0.06)
	await tween.finished
	queue_free()
