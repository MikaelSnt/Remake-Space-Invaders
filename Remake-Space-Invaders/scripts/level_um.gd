extends Node2D

@export var cena_boss_espaco: PackedScene
@export var cena_boss_dragao: PackedScene
@export var cena_boss_oceano: PackedScene


@onready var fundo_espaco: AnimatedSprite2D = $fundos/fundo_espaco
@onready var fundo_oceano: AnimatedSprite2D = $fundos/fundo_oceano
@onready var fundo_medieval: AnimatedSprite2D = $fundos/fundo_medieval
@onready var horda_inimigos: Node2D = $Horda_inimigos
@onready var musica_oceano: AudioStreamPlayer2D = $musica_oceano
@onready var musica_espaco: AudioStreamPlayer2D = $musica_espaco
@onready var musica_medieval: AudioStreamPlayer2D = $musica_medieval

const cena_pausar := preload("res://menus/pause.tscn")
const iniciar_fase := preload("res://prefabs/iniciar_fase.tscn")
var boss_apareceu_na_fase := false
var horda_anterior := 0
var musica_anterior := false
func _ready() -> void: # add uma cena de 3, 2, 1 e dps apaga ela, passa a horda atual  e atualiza a musica 
	get_tree().paused = true
	var ini = iniciar_fase.instantiate()
	get_tree().current_scene.call_deferred("add_child", ini)
	await get_tree().create_timer(3.0).timeout
	ini.queue_free()
	get_tree().paused = false
	horda_anterior = GameManager.horda_atual
	atualizar_musica()
func _physics_process(_delta: float) -> void:
	if horda_anterior != GameManager.horda_atual: # só troca cenário e música quando a horda muda
		horda_anterior = GameManager.horda_atual
		mudar_cenario(GameManager.horda_atual)
		atualizar_musica()
	atualizar_musica()
func mudar_cenario(horda: int) -> void: #muda o cenario ativando e desativando os outros 
	match horda: 
		1:
			musica_oceano.play()
			fundo_oceano.visible = true
			fundo_medieval.visible = false
			fundo_espaco.visible = false
		2:
			musica_medieval.play()
			fundo_oceano.visible = false
			fundo_medieval.visible = true
			fundo_espaco.visible = false
		_:
			musica_espaco.play()
			fundo_oceano.visible = false
			fundo_medieval.visible = false
			fundo_espaco.visible = true
func atualizar_musica() -> void: # se for false ele para todas 
	if GameManager.tocar_musica == false:
		parar_todas_musicas()
		return
	match GameManager.horda_atual:  #muda a musica  ativando e desativando os outros 
		1:
			if musica_medieval.playing:
				musica_medieval.stop()
			if musica_espaco.playing:
				musica_espaco.stop()
			if musica_oceano.playing == false:
				musica_oceano.play()
		2:
			if musica_oceano.playing:
				musica_oceano.stop()
			if musica_espaco.playing:
				musica_espaco.stop()
			if musica_medieval.playing == false:
				musica_medieval.play()
		_:
			if musica_oceano.playing:
				musica_oceano.stop()
			if musica_medieval.playing:
				musica_medieval.stop()
			if musica_espaco.playing == false:
				musica_espaco.play()
func parar_todas_musicas() -> void: #para todas as musicas 
	musica_oceano.stop()
	musica_medieval.stop()
	musica_espaco.stop()
func _on_timer_timeout() -> void: 
	if GameManager.passou_de_fase: # não spawna boss durante a passagem  de fase
		return
	if randf() < 0.40: # 40% de chance de pular o spawn neste tick do timer
		return
	var cena_escolhida: PackedScene = null # define qual cena de boss será instanciada
	match GameManager.horda_atual:
		1:
			cena_escolhida = cena_boss_oceano
		2:
			cena_escolhida = cena_boss_dragao
		3:
			cena_escolhida = cena_boss_espaco

	if cena_escolhida: # garantia 
		var _boss := cena_escolhida.instantiate() 
		add_child(_boss) # add o boss 
func _unhandled_input(event: InputEvent) -> void: #abre o menu e pausa o jogo 
	if event.is_action_pressed("pausar"): 
		var instanciando = cena_pausar.instantiate() 
		get_tree().current_scene.call_deferred("add_child", instanciando)
		get_tree().paused = true
