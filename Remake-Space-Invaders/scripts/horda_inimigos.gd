extends Node2D
@export_group("Grade por Linhas")
var cenas_da_horda: Array[PackedScene] = [] # So para ser mudada dps
@export var cenas_fase_1: Array[PackedScene] = [] # inimigos do  oceano
@export var cenas_fase_2: Array[PackedScene] = [] # inimigos medievais 
@export var cenas_fase_3: Array[PackedScene] = [] # inimgos do espaco
@export var colunas:= 11 
@export var espacamento:= Vector2(75.0, 65.0) # distancia em x e y
@export var altura_inicial:= 200.0 # altura da grade 

@export_group("Movimento")
@export var velocidade_inicial:= 30.0 # velocidade do começo da horda 
@export var velocidade_maxima:= 260.0 # maxima  para quando sobra poucos 
@export var descida:= 35.0 # o quando desce quando bate na parede 
@export var margem_borda:= 25.0 # distancia para virar e o sprite não sair da tela 
 
@export_group("Tiros")
@export var cena_tiro_inimigo: PackedScene 
@export var intervalo_tiro_min:= 1.0 # tempo entre um tiro e outro 
@export var intervalo_tiro_max:= 2.5
@export var max_tiros_simultaneos:= 2 # max de tiro que podem atirar de uma vez 

@export_group("Hordas")
@export var aumento_velocidade_por_onda := 5.0 # quanto a velocidade da horda sobe 
@export var descida_inicial_por_onda := 20.0 # quanto a descida aumenta por horda 
@export var altura_maxima_inicial_y := 420.0 # Trava para a horda não nascer em cima dos escudos

const iniciar_fase := preload("res://prefabs/iniciar_fase.tscn")
var direcao:= 1 # 1 = direita, -1 = esquerda
var total_inimigos_inicial: = 0 # guarda quantos inimigos nasceram na onda para calcular aceleração 
var cronometro_tiro:= 0.0 # conta o tempo acumulado desde o último tiro inimigo 
var proximo_tiro:= 1.5 # tempo sorteado para o próximo disparo inimigo
var mudando_de_horda := false # Vai servir so para não criar Trocentos inimigos 
func _ready() -> void:
	remove_from_group("tirar_da_tela") # uma hora para achar essa bomba
	criar_horda() # monta a grade 
	proximo_tiro = randf_range(intervalo_tiro_min, intervalo_tiro_max) # sorteia o intervalo do primeiro tiro

func _physics_process(delta: float) -> void:
	if mudando_de_horda: # trava o loop enquanto a transição de onda está acontecendo
		return
	var vivos := get_children() # pega os inimigos que ainda estão vivos 
	if vivos.is_empty(): # se nao tem nenhum vivo, começa outra 
		mudando_de_horda = true
		GameManager.passou_de_fase = true
		for tirar in get_tree().get_nodes_in_group("tirar_da_tela"): # limpa ou desativa itens nesse grupo para sumirem na troca de fase
			if tirar.has_method("desativar_powerups"):
				tirar.desativar_powerups()
			else:
				tirar.queue_free()
		await  get_tree().create_timer(0.5).timeout # pausa antes de spawnar a próxima onda
		iniciar_nova_onda() # chama 
		mudando_de_horda = false # libera para a nova onda
		return
	# pega o valor da tela padrao  e não da camera 
	var largura_tela := get_viewport_rect().size.x
	var limite_esquerdo := margem_borda
	var limite_direito := largura_tela - margem_borda

	# Acelera os inimigos quando eles vao morrendo 
	var proporcao_mortos := 1.0 - (float(vivos.size()) / float(total_inimigos_inicial)) # calcula a proporção de inimigos mortos para acelerar a grade
	var velocidade_atual := lerpf(velocidade_inicial, velocidade_maxima, pow(proporcao_mortos, 1.5)) # acelera devagar no começo e aperta mais na reta final
	if vivos.size() == 1: # deixa o último inimigo bem mais rápido  
		velocidade_atual = velocidade_maxima * 2.5 
	position.x += direcao * velocidade_atual * delta # move todos 
	
	# Verifica se algum inimigo vivo encostou na borda da câmera
	var bateu_na_borda := false
	for inimigo in vivos:
		if (direcao == 1 and inimigo.global_position.x >= limite_direito) or (direcao == -1 and inimigo.global_position.x <= limite_esquerdo):
			bateu_na_borda = true
			break
	cronometro_tiro += delta # avança o relógio dos tiros inimigos
	if cronometro_tiro >= proximo_tiro: # hora de atirar
		cronometro_tiro = 0.0 # zera 
		proximo_tiro = randf_range(intervalo_tiro_min, intervalo_tiro_max) # sorteia 
		disparar_linha_de_frente()
	if bateu_na_borda: # se alguém encostou na parede, inverte e desce
		direcao *= -1
		direcao *= -1
		position.y += descida
func criar_horda() -> void:
	velocidade_inicial *= GameManager.inicio_mais_rapido # mutiplica caso tenha passado as 3 hordas
	match  GameManager.horda_atual:
		1:
			cenas_da_horda = cenas_fase_1
		2:
			cenas_da_horda = cenas_fase_2
		_:
			cenas_da_horda = cenas_fase_3
	if cenas_da_horda.is_empty(): # so para não da erro quando tava sem os inimigos 
		return
		
	# Centraliza a grade  de acordo com o tamanho da tela 
	var largura_tela := get_viewport_rect().size.x
	var largura_grade := (colunas - 1) * espacamento.x
	var inicio_x := (largura_tela / 2.0) - (largura_grade / 2.0)

	for linha in range(cenas_da_horda.size()): # Muda o Y 
		var cena_atual := cenas_da_horda[linha] # pega o  inimigo daquela linha
		for coluna in range(colunas): # Muda o X 
			var inimigo := cena_atual.instantiate() # instancia o inimigo na cena
			inimigo.position = Vector2(
				inicio_x + (coluna * espacamento.x), 
				altura_inicial + (linha * espacamento.y)
			) # posiciona cada inimigo dentro da grade
			add_child(inimigo) # adiciona o inimigo como filho para entrar na contagem de vivo

	total_inimigos_inicial = get_child_count() # salva o total inicial da onda

func disparar_linha_de_frente() -> void:
	if not cena_tiro_inimigo: # so para nao da erro quando nao tinha tiro 
		return

	# Limita quantos tiros inimigos podem existir ao mesmo tempo na tela 
	if get_tree().get_nodes_in_group("attack_inimigo").size() >= max_tiros_simultaneos:
		return

	# Mapeia cada coluna (position.x) para o inimigo vivo mais baixo (maior position.y)
	var frente_por_coluna: Dictionary = {} # guarda o inimigo mais baixo (linha de frente) de cada coluna
	for inimigo in get_children(): # passa por  todos os inimigos vivos da grade
		if inimigo is Node2D: # garantia para não da erro 
			var chave_coluna := roundi(inimigo.position.x) # arredonda o X 
			if not frente_por_coluna.has(chave_coluna) or inimigo.position.y > frente_por_coluna[chave_coluna].position.y: # se a coluna ainda está vazia ou se esse inimigo está mais embaixo (Y maior)
				frente_por_coluna[chave_coluna] = inimigo # salva esse inimigo como o atirador da frente nessa coluna
 
	var atiradores := frente_por_coluna.values() # pega só os inimigos que estão na frente de cada coluna
	if atiradores.is_empty(): 
		return

	var escolhido: Node2D = atiradores.pick_random() # sorteia qual inimigo da frente vai atirar
	escolhido.atirando()
	var tiro := cena_tiro_inimigo.instantiate()
	tiro.sou_inimigo = escolhido.sou_inimigo # copia para mudar o sprite  de inimigo para o tiro do inimigo certo
	tiro.global_position = escolhido.global_position + Vector2(0.0, 32.0) # nasce abaixo
	get_parent().add_child(tiro)
	tiro.mudando_sprite() # muda 
	
func iniciar_nova_onda() -> void:
	GameManager.passou_de_fase = false # libera o estado de transição para a nova onda
	if GameManager.horda_atual >= 3: # se passar de 3, aumenta os atributos iniciais  
		GameManager.avancar_horda()
		velocidade_inicial = 60.0
		altura_inicial = 180.0
		max_tiros_simultaneos = 3
	else: # aumenta devagarinho 
		GameManager.horda_atual += 1
		velocidade_inicial = min(velocidade_inicial + aumento_velocidade_por_onda, velocidade_maxima) # aumenta a velocidade base da onda sem passar do limite máximo
		altura_inicial = min(altura_inicial + descida_inicial_por_onda, altura_maxima_inicial_y) # desce o ponto inicial da grade sem passar da trava para não invadir os escudos
		max_tiros_simultaneos += 1
	for escudo in get_tree().get_nodes_in_group("escudos"): # atualiza e reseta os escudos da fase
			escudo.mudar_sprite()
			escudo.resetar_escudo()
	position = Vector2.ZERO
	direcao = 1
	cronometro_tiro = 0.0
	criar_horda()
func _unhandled_input(event: InputEvent) -> void:
	# Atalho para ajudar a passar a fase 
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_P:
			for inimigo in get_children():
				inimigo.queue_free()
