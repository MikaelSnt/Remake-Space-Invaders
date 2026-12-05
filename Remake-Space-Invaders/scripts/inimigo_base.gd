extends Area2D
class_name Inimigo_base #Criando uma class base 

const MORTE = preload("uid://7uu0w54x3chr") # é um script então vou criar nele o som 

@export_group("Atributos")
@export var vida := 1
@export var pontos := 1 # eu mudo em cada inimigo 
@export var sou_inimigo := 0  # identifica o tipo de inimigo 
@export_range(0.0, 1.0) var chance_drop:= 0.12  # 12%


@export_group("Movimentação") #para ficar bonitinho quando a gente for mexer 
@export var velocidade := 80.0
@export var tempo_para_virar:= 2.0 # Segundos andando para um lado antes de voltar
@export var descida:= 20. # Quanto desce quando ele voltar  
@export var direcao:= 1 # 1 = direita, -1 = esquerda

#Referencias 
@onready var animation_player: AnimationPlayer = $AnimationPlayer
var audio_morte : AudioStreamPlayer2D 
var powerups_cena := "res://prefabs/powerups.tscn"

var cronometro:= 0.0 # em float pq da para contar melhor 
var encostou_direita: bool = false
var encostou_esquerda: bool = false
func _ready() -> void: # conecta por aqui pq não é uma cena 
	area_entered.connect(_on_area_entered) 
	area_exited.connect(_on_area_exited)
func receber_dano(dano: int) -> void: # tira a vida, e chama morrer se zerar
	vida -= dano
	if vida <= 0:
		morrer()
func _on_area_entered(area: Area2D) -> void: # olha se escabarrou nas paredes ou no limite_invasao que ta no player 
	if area.is_in_group("limite_invasao"):
		GameManager.game_over()
	if area.is_in_group("escudos"): # causa dano no escudo para ele sumir 
		area.receber_dano(1)
	if area.is_in_group("parede_direita"):
		encostou_direita = true
	elif area.is_in_group("parede_esquerda"):
		encostou_esquerda = true
func _on_area_exited(area: Area2D) -> void: # se saiu das paredes 
	if area.is_in_group("parede_direita"):
		encostou_direita = false
	elif area.is_in_group("parede_esquerda"):
		encostou_esquerda = false
		
func atirando(): # animação de tiro 
	animation_player.play("preparando_tiro") 
	await animation_player.animation_finished
	animation_player.queue("idle") # queue coloca na fila 

func tentar_dropar_powerup() -> void:
	if randf() <= chance_drop: # sorteia de 0.0 a 1.0 e compara com a chance inicial
		var cena_powerups := load(powerups_cena) # carrega a cena do powerups
		var item = cena_powerups.instantiate() # cria a instância do item
		item.tipo = randi() % 4 # Sorteia  entre os 4 powerups 
		item.global_position = global_position # passa a position 
		get_tree().current_scene.call_deferred("add_child", item) # add a cena 

func morrer() -> void:
	GameManager.adicionar_pontos(pontos) # soma os pontos do inimigo 
	audio_morte = AudioStreamPlayer2D.new() # cria player de som 
	audio_morte.stream = MORTE # passa o audio para ele 
	add_child(audio_morte) # add audio  ao inimigo 
	tentar_dropar_powerup() # tenta soltar um powerup ao morrer
	var tween := create_tween() #Fazer piscar por script pq tem uma ruma e ia ser mt trabalho 
	if GameManager.tocar_som: # chama o som 
		audio_morte.play()
	tween.tween_property(self, "modulate", Color.RED, 0.06)
	tween.tween_property(self, "modulate", Color.WHITE, 0.06)
	tween.tween_property(self, "modulate", Color.RED, 0.06)
	tween.tween_property(self, "modulate", Color.WHITE, 0.06)
	await tween.finished 
	queue_free()  
