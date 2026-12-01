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

var boss_apareceu_na_fase := false
var horda_anterior := 0
func _physics_process(_delta: float) -> void:
	if horda_anterior != GameManager.horda_atual:
		horda_anterior = GameManager.horda_atual
		mudar_cenario(GameManager.horda_atual)
	if GameManager.tocar_musica == false:
		musica_oceano.stop()
		musica_medieval.stop()  
		musica_espaco.stop()
func mudar_cenario(horda: int) -> void:
	musica_oceano.stop()
	musica_medieval.stop()   
	musica_espaco.stop()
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
func _on_timer_timeout() -> void:
	if GameManager.passou_de_fase:
		return
	if randf() < 0.40:
		return
	var cena_escolhida: PackedScene = null
	match GameManager.horda_atual:
		1:
			cena_escolhida = cena_boss_oceano
		2:
			cena_escolhida = cena_boss_dragao
		3:
			cena_escolhida = cena_boss_espaco

	if cena_escolhida:
		var boss := cena_escolhida.instantiate()
		add_child(boss)
