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
var tocar_som := true
var veio_pelo_menu := true
func _ready() -> void:
	abrir_dados() # Carrega os dados
func resetar_jogo() -> void: # Reseta tudo ao inicial 
	pontuacao = 0 
	vidas = 3
	horda_atual = 1
	jogo_acabou = false 
	passou_de_fase = false
	inicio_mais_rapido = 1.0
	get_tree().paused = false
	get_tree().call_deferred("change_scene_to_file", "res://levels/level_um.tscn") # muda a cena para o inicio, funciona melhor para o  game_over
func adicionar_pontos(valor: int) -> void: 
	if jogo_acabou: # não soma ponto depois que o jogo acabou
		return
	pontuacao += valor # soma 
	if pontuacao > highscore: # atualiza o recorde 
		highscore = pontuacao
		salvar_dados() # salva tudo 
func perder_vida(dano: int = 1) -> void:
	if jogo_acabou:
		return
	vidas -= dano # tira vida 
	if vidas <= 0: # se zerou  chama game_over
		game_over()
func game_over() -> void:
	if jogo_acabou:
		return
	jogo_acabou = true 
	if pontuacao > highscore: # garante salvar  o recorde  
		highscore = pontuacao
		salvar_dados()
	get_tree().call_deferred("change_scene_to_file", "res://menus/game_over.tscn") #chama a cena do game_over
func salvar_dados() -> void:# Salvando as coisas 
	var arquivo := FileAccess.open(SAVE, FileAccess.WRITE) # abre ou cria o arquivo de save 
	if arquivo:
		arquivo.store_32(highscore)  # salva o recorde como inteiro de 32 bits
		arquivo.store_8(int(tocar_som))  # salva som (1 ou 0) em 1 byte
		arquivo.store_8(int(tocar_musica)) # Faz a msm com  a musica 

func abrir_dados() -> void: # Carregando as coisas salvas 
	if FileAccess.file_exists(SAVE): # só tenta ler se o arquivo já existir
		var arquivo := FileAccess.open(SAVE, FileAccess.READ) # abre o arquivo apenas para leitura
		if arquivo: # lê o recorde na mesma ordem em que foi salvo
			highscore = arquivo.get_32() 
			tocar_som = arquivo.get_8() !=  0  # e o != 0, converte de volta para booleano
			tocar_musica = arquivo.get_8() != 0
func avancar_horda():
	horda_atual += 1 # avança para a próxima horda
	if horda_atual > 3:  # se passou da horda 3, reinicia 
		horda_atual = 1
		inicio_mais_rapido += 0.6 # volta mais rapido dps de reiniciar 
