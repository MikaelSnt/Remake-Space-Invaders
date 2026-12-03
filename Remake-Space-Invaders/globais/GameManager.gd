extends Node
#Vai ligar as cenas e pontuaçoes

const SAVE := "user://recorde.save"
var pontuacao := 0 
var vidas := 3 
var horda_atual := 1 
var jogo_acabou := false
var passou_de_fase := false
var highscore := 0 
var tempo_powerups := 0.0
var icone_power := -1
var tocar_musica := true
var inicio_mais_rapido:= 1.0
var esta_no_celular := false
func _ready() -> void:
	abrir_recorde()
func resetar_jogo() -> void:
	pontuacao = 0
	vidas = 3
	horda_atual = 1
	jogo_acabou = false 
	passou_de_fase = false
	inicio_mais_rapido = 1.0
	get_tree().paused = false
	get_tree().call_deferred("change_scene_to_file", "res://levels/level_um.tscn")
func adicionar_pontos(valor: int) -> void: 
	if jogo_acabou:
		return
	pontuacao += valor
	if pontuacao > highscore:
		highscore = pontuacao
		salvar_recorde()
func perder_vida(dano: int = 1) -> void:
	if jogo_acabou:
		return
	vidas -= dano
	if vidas <= 0:
		game_over()
func game_over() -> void:
	if jogo_acabou:
		return
	jogo_acabou = true
	if pontuacao > highscore:
		highscore = pontuacao
		salvar_recorde()
	get_tree().call_deferred("change_scene_to_file", "res://menus/game_over.tscn")
func salvar_recorde() -> void:
	var arquivo := FileAccess.open(SAVE, FileAccess.WRITE)
	if arquivo:
		arquivo.store_32(highscore) 
func abrir_recorde() -> void:
	if FileAccess.file_exists(SAVE):
		var arquivo := FileAccess.open(SAVE, FileAccess.READ)
		if arquivo:
			highscore = arquivo.get_32() 
func avancar_horda():
	horda_atual += 1
	if horda_atual > 3:
		horda_atual = 1
		inicio_mais_rapido += 0.6
