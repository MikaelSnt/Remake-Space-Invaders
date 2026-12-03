extends Node2D
@export_group("Grade por Linhas")
var cenas_da_horda: Array[PackedScene] = [] # So para ser mudada dps
@export var cenas_fase_1: Array[PackedScene] = [] # inimigos do  oceano
@export var cenas_fase_2: Array[PackedScene] = [] # inimigos medievais 
@export var cenas_fase_3: Array[PackedScene] = [] # inimgos do espaco
@export var colunas:= 11
@export var espacamento:= Vector2(75.0, 65.0)
@export var altura_inicial:= 200.0

@export_group("Movimento")
@export var velocidade_inicial:= 30.0
@export var velocidade_maxima:= 260.0
@export var descida:= 35.0
@export var margem_borda:= 25.0

@export_group("Tiros")
@export var cena_tiro_inimigo: PackedScene
@export var intervalo_tiro_min:= 1.0
@export var intervalo_tiro_max:= 2.5
@export var max_tiros_simultaneos:= 2

@export_group("Hordas")
@export var aumento_velocidade_por_onda := 5.0
@export var descida_inicial_por_onda := 20.0
@export var altura_maxima_inicial_y := 420.0 # Trava para a horda não nascer em cima dos escudos

var direcao:= 1 # 1 = direita, -1 = esquerda
var total_inimigos_inicial: = 0
var cronometro_tiro:= 0.0
var proximo_tiro:= 1.5
var mudando_de_horda := false # Vai servir so para não criar Trocentos inimigos 
func _ready() -> void:
	criar_horda()
	proximo_tiro = randf_range(intervalo_tiro_min, intervalo_tiro_max)

func _physics_process(delta: float) -> void:
	if mudando_de_horda:
		return
	var vivos := get_children()
	if vivos.is_empty():
		mudando_de_horda = true
		GameManager.passou_de_fase = true
		for tiros in get_tree().get_nodes_in_group("tiros"):
			tiros.queue_free()
		await  get_tree().create_timer(0.5).timeout
		iniciar_nova_onda()
		mudando_de_horda = false
		return
	# Agora ele pega o valor da tela padrao e nao da camera 
	var largura_tela := get_viewport_rect().size.x
	var limite_esquerdo := margem_borda
	var limite_direito := largura_tela - margem_borda

	# Acelera os inimigos quando eles vao morrendo 
	var proporcao_mortos := 1.0 - (float(vivos.size()) / float(total_inimigos_inicial))
	var velocidade_atual := lerpf(velocidade_inicial, velocidade_maxima, pow(proporcao_mortos, 1.5))
	if vivos.size() == 1:
		velocidade_atual = velocidade_maxima * 2.5 
	position.x += direcao * velocidade_atual * delta
	
	# Verifica se algum inimigo vivo encostou na borda da câmera
	var bateu_na_borda := false
	for inimigo in vivos:
		if (direcao == 1 and inimigo.global_position.x >= limite_direito) or (direcao == -1 and inimigo.global_position.x <= limite_esquerdo):
			bateu_na_borda = true
			break
	cronometro_tiro += delta
	if cronometro_tiro >= proximo_tiro:
		cronometro_tiro = 0.0
		proximo_tiro = randf_range(intervalo_tiro_min, intervalo_tiro_max)
		disparar_linha_de_frente()
	if bateu_na_borda:
		direcao *= -1
		position.y += descida
func criar_horda() -> void:
	velocidade_inicial *= GameManager.inicio_mais_rapido
	match  GameManager.horda_atual:
		1:
			cenas_da_horda = cenas_fase_1
		2:
			cenas_da_horda = cenas_fase_2
		_:
			cenas_da_horda = cenas_fase_3
	if cenas_da_horda.is_empty():
		return
		
	# Centraliza a grade horizontalmente de acordo com o tamanho da Camera2D
	var largura_tela := get_viewport_rect().size.x
	var largura_grade := (colunas - 1) * espacamento.x
	var inicio_x := (largura_tela / 2.0) - (largura_grade / 2.0)

	for linha in range(cenas_da_horda.size()): # Muda o Y
		var cena_atual := cenas_da_horda[linha]
		for coluna in range(colunas): # Muda o X 
			var inimigo := cena_atual.instantiate()
			inimigo.position = Vector2(
				inicio_x + (coluna * espacamento.x), 
				altura_inicial + (linha * espacamento.y)
			)
			add_child(inimigo)

	total_inimigos_inicial = get_child_count()

func disparar_linha_de_frente() -> void:
	if not cena_tiro_inimigo:
		return

	# Limita quantos tiros inimigos podem existir ao mesmo tempo na tela 
	if get_tree().get_nodes_in_group("attack_inimigo").size() >= max_tiros_simultaneos:
		return

	# Mapeia cada coluna (position.x) para o inimigo vivo mais baixo (maior position.y)
	var frente_por_coluna: Dictionary = {}
	for inimigo in get_children():
		if inimigo is Node2D:
			var chave_coluna := roundi(inimigo.position.x)
			if not frente_por_coluna.has(chave_coluna) or inimigo.position.y > frente_por_coluna[chave_coluna].position.y:
				frente_por_coluna[chave_coluna] = inimigo

	var atiradores := frente_por_coluna.values()
	if atiradores.is_empty():
		return

	var escolhido: Node2D = atiradores.pick_random()
	escolhido.atirando()
	var tiro := cena_tiro_inimigo.instantiate()
	tiro.global_position = escolhido.global_position + Vector2(0.0, 32.0)
	get_parent().add_child(tiro)
	
func iniciar_nova_onda() -> void:
	GameManager.passou_de_fase = false

	if GameManager.horda_atual >= 3:
		GameManager.avancar_horda()
		velocidade_inicial = 60.0
		altura_inicial = 180.0
		max_tiros_simultaneos = 3
	else:
		GameManager.horda_atual += 1
		velocidade_inicial = min(velocidade_inicial + aumento_velocidade_por_onda, velocidade_maxima)
		altura_inicial = min(altura_inicial + descida_inicial_por_onda, altura_maxima_inicial_y)
		max_tiros_simultaneos += 1
	for escudo in get_tree().get_nodes_in_group("escudos"):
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
