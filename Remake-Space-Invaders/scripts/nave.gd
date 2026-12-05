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
@onready var collision_nave: CollisionShape2D = $collision_nave
@onready var nave: CharacterBody2D = $"."
@onready var tiro: AudioStreamPlayer2D = $tiro
@onready var explosao: AudioStreamPlayer2D = $explosao


#powerups
var tiro_forte_ativo := false
var tiro_duplo_ativo := false
var invuneravel := false
func _ready(): #Posição inicial da nave
	process_mode = Node.PROCESS_MODE_ALWAYS # para rodar a animaçao dela msm parada 
	var marcador := get_parent().get_node_or_null("Player_position") as Node2D # para marcar o lugar que eu quero  que ela spawne no lvl 
	if marcador:
		global_position = marcador.global_position
	posicao_inicial = global_position
	carregando_a_cena = load(attack_player) # carregando o attack_player 
	margem_tela = (sprite_nave.sprite_frames.get_frame_texture("idle", 0).get_width()) #pega o valor exato do tamanho do sprite 
func _physics_process(_delta: float) -> void: #Inputs vou colocar A e D tbm
	if get_tree().paused: # parar o player 
		return 
	altera_som() # atualiza volume 
	GameManager.tempo_powerups = timer_powerups.time_left # sincroniza o tempo com o HUD 
	if sprite_inicial != GameManager.horda_atual: #se a hora mudou, ele muda 
		mudando_sprite()
	var direcao_player := 0.0 # Sem isso a nave fica a milhao 
	if Input.is_action_pressed("ui_left") or Input.is_action_pressed("esquerda"):
		direcao_player -= 1.0
	if Input.is_action_pressed("ui_right") or Input.is_action_pressed("direita"):
		direcao_player += 1.0
	movimento_player(direcao_player) 
	if  GameManager.esta_no_celular: #se tiver no celular ele chama sem precisa clicar em nada 
		atirar()
	elif Input.is_action_just_pressed("atirar"):
		atirar()
func movimento_player(direcao_player) -> void:#Movimentação da nave
	velocity.x = direcao_player * velocidade # move 
	velocity.y = 0.0 # nao move para cima 
	move_and_slide() # pq é um CharacterBody2D
	
	var largura_tela := get_viewport_rect().size.x
	global_position.x = clampf(global_position.x, margem_tela, largura_tela - margem_tela) #nao deixa sair da tela e a margem para nao corta a nave 

func atirar() -> void:
	if get_tree().paused:
		return
	if get_tree().get_nodes_in_group("attack_player").size() > 0: # litima a 1 tiro na tela  
		return
	if tiro_duplo_ativo: # ativa do tiro duplo e coloca um do lado do outro 
		instanciar_tiro(ponto_de_tiro.global_position + Vector2(-22.0, 0.0))
		instanciar_tiro(ponto_de_tiro.global_position + Vector2(22.0, 0.0))
	else:
		instanciar_tiro(ponto_de_tiro.global_position) # tiro normal 
	var animacao_tiro := "preparando_tiro_%d" % GameManager.horda_atual # chama o tiro da nave  atual 
	var idle_dnv := "idle_%d" % GameManager.horda_atual # msm coisa com o idle da nave atual 
	animation_player.play(animacao_tiro)
	animation_player.queue(idle_dnv)

func instanciar_tiro(posicao_spawn: Vector2) -> void:
	var tiro_atual := carregando_a_cena.instantiate() # carrega o tiro 
	tiro_atual.global_position = posicao_spawn  
	if tiro_forte_ativo: #ativa 
		tiro_atual.perfuracoes = 1 # vara os inimigos  
		tiro_atual.scale = Vector2(4.595, 4.595) # muda o tamanho 
		tiro_atual.modulate = Color(1.0, 0.85, 0.2) # muda a cor 
	get_parent().add_child(tiro_atual) # add 

func receber_dano_player(dano) -> void:	
	if get_tree().paused:
		return
	get_tree().paused = true
	timer_powerups.stop() # para o timer de powerup 
	desativar_powerups() # para os powerup 
	for tiros in get_tree().get_nodes_in_group("tiros"): # tira todos o tiros da tela 
		tiros.queue_free()
	var explosao := "explosao_%d" % GameManager.horda_atual # chama da nave  atual
	animation_player.play(explosao)
	GameManager.perder_vida(dano) # chama a função para se ligar com o hud tambem 
	await animation_player.animation_finished
	if GameManager.jogo_acabou:
		return
	mudando_sprite() # garantia 
	global_position = posicao_inicial
	get_tree().paused = false
	
func mudando_sprite() -> void:
	sprite_inicial = GameManager.horda_atual # garantia 
	var animacao_atual := "idle_%d" % sprite_inicial # muda o idle da nave atual 
	if animation_player.has_animation(animacao_atual):
		animation_player.play(animacao_atual) # chama o idle 

func ativar_powerup(tipo: int): 
	desativar_powerups() # desativa o powerup anterior 
	GameManager.icone_power = tipo # chama o icone para o hud 
	match tipo: # ativa os poderes 
		0: 
			tiro_forte_ativo = true
		1: 
			tiro_duplo_ativo = true
		2: 
			velocidade = velocidade_base * 1.65 
		3: 
			invuneravel = true  
			animation_player.play("invu")
			nave.collision_layer = 1 << 7 # muda a layer para ele nao ser atingido e continuar pegando os powerups 
	if invuneravel:
		timer_powerups.start(3.0) # menos tempo para esse 
	else:
		timer_powerups.start(5.0)
func desativar_powerups(): # desativa tudo 
	tiro_forte_ativo = false
	tiro_duplo_ativo = false
	velocidade = velocidade_base
	nave.collision_layer = 1 << 0
	invuneravel = false
	nave.modulate = Color(1.0, 1.0, 1.0, 1.0)
func _on_timer_powerups_timeout() -> void: # quando o tempo acabar 
	desativar_powerups()

func altera_som():# ativa som 
	if GameManager.tocar_som == false:
		tiro.volume_db = -80.0
		explosao.volume_db = -80.0
	else:
		tiro.volume_db = 10
		explosao.volume_db = 10
