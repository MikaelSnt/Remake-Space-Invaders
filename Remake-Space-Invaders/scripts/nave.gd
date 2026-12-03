extends CharacterBody2D

#instancias 
var attack_player := "res://prefabs/attack_generico_player.tscn"
var carregando_a_cena: PackedScene 
@export var cena_nave_espaco: AnimatedSprite2D
@export var cena_nave_medieval: Sprite2D
@export var cena_nave_oceano: Sprite2D

#Atributos iniciais
var sprite_inicial := 0
var posicao_inicial := Vector2(540, 900)
var velocidade_base := 250.0
var velocidade := 250.0
var margem_tela := 0.0 # eu vou pegar o valor exato no ready 

#Referencias, é tipo um Ponteiro que Aponta para o que eu to referenciando 
@onready var ponto_de_tiro: Marker2D = $PontoDeTiro
@onready var sprite_nave: AnimatedSprite2D = $sprite_nave
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var timer_powerups: Timer = $timer_powerups


#powerups
var tiro_forte_ativo := false
var tiro_duplo_ativo := false

func _ready(): #Posição inicial da nave
	process_mode = Node.PROCESS_MODE_ALWAYS
	var marcador := get_parent().get_node_or_null("Player_position") as Node2D
	if marcador:
		global_position = marcador.global_position
	posicao_inicial = global_position
	carregando_a_cena = load(attack_player)
	margem_tela = (sprite_nave.sprite_frames.get_frame_texture("idle", 0).get_width()) #pega o valor exato do tamanho do sprite 
func _physics_process(_delta: float) -> void: #Inputs vou colocar A e D tbm
	if get_tree().paused:
		return 
	GameManager.tempo_powerups = timer_powerups.time_left
	if sprite_inicial != GameManager.horda_atual:
		mudando_sprite()
	var direcao_player := 0.0 # Sem isso a nave fica a milhao 
	if Input.is_action_pressed("ui_left") or Input.is_action_pressed("esquerda"):
		direcao_player -= 1.0
	if Input.is_action_pressed("ui_right") or Input.is_action_pressed("direita"):
		direcao_player += 1.0
	movimento_player(direcao_player)
	if  GameManager.esta_no_celular:
		atirar()
	elif Input.is_action_just_pressed("atirar"):
		atirar()
func movimento_player(direcao_player) -> void:#Movimentação da nave
	velocity.x = direcao_player * velocidade
	velocity.y = 0.0
	move_and_slide()
	
	var largura_tela := get_viewport_rect().size.x
	global_position.x = clampf(global_position.x, margem_tela, largura_tela - margem_tela)

func atirar() -> void:
	if get_tree().paused:
		return
	if get_tree().get_nodes_in_group("attack_player").size() > 0:
		return
	if tiro_duplo_ativo:
		instanciar_tiro(ponto_de_tiro.global_position + Vector2(-22.0, 0.0))
		instanciar_tiro(ponto_de_tiro.global_position + Vector2(22.0, 0.0))
	else:
		instanciar_tiro(ponto_de_tiro.global_position)
	var animacao_tiro := "preparando_tiro_%d" % GameManager.horda_atual
	var idle_dnv := "idle_%d" % GameManager.horda_atual
	animation_player.play(animacao_tiro)
	animation_player.queue(idle_dnv)

func instanciar_tiro(posicao_spawn: Vector2) -> void:
	var tiro_atual := carregando_a_cena.instantiate()
	tiro_atual.global_position = posicao_spawn
	if tiro_forte_ativo:
		tiro_atual.perfuracoes = 1 # vara os inimigos 
		tiro_atual.scale = Vector2(1.4, 1.4)
		tiro_atual.modulate = Color(1.0, 0.85, 0.2)
	get_parent().add_child(tiro_atual)

func receber_dano_player(dano) -> void:	
	if get_tree().paused:
		return
	get_tree().paused = true
	timer_powerups.stop()
	desativar_powerups()
	for tiros in get_tree().get_nodes_in_group("tiros"):
		tiros.queue_free()
	animation_player.play("explosao")
	GameManager.perder_vida(dano)
	await animation_player.animation_finished
	if GameManager.jogo_acabou:
		return
	mudando_sprite()
	global_position = posicao_inicial
	get_tree().paused = false
	
func mudando_sprite() -> void:
	sprite_inicial = GameManager.horda_atual
	var animacao_atual := "idle_%d" % sprite_inicial
	if animation_player.has_animation(animacao_atual):
		animation_player.play(animacao_atual)

func ativar_powerup(tipo: int):
	desativar_powerups()
	GameManager.icone_power = tipo
	match tipo:
		0: 
			tiro_forte_ativo = true
		1: 
			tiro_duplo_ativo = true
		2: 
			velocidade = velocidade_base * 1.65
	timer_powerups.start(5.0)
func desativar_powerups():
	tiro_forte_ativo = false
	tiro_duplo_ativo = false
	velocidade = velocidade_base

func _on_timer_powerups_timeout() -> void:
	desativar_powerups()
