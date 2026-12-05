extends Control
@onready var jogar_btn: Button = $jogar_btn
@onready var quitar_btn: Button = $quitar_btn
@onready var highscore: Label = $highscore
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var som_selecionar: AudioStreamPlayer2D = $som_selecionar
@onready var musica_menu_inicial: AudioStreamPlayer2D = $musica_menu_inicial
@onready var comandos: Label = $comandos
@onready var comandos_2: Label = $comandos2
@onready var comandos_3: Label = $comandos3

func _ready() -> void:# if para tocar a musica caso esteja ativada, tem varios outros ifs desses
	if GameManager.tocar_musica: 
		musica_menu_inicial.play()
	so_por_causa_do_animation()
	animation_player.play("entrada") # faz a animaçãozinha
	animation_player.queue("idle") # deixa os comandos piscando 
	if OS.has_feature("mobile"): #Se for um celular 
		GameManager.esta_no_celular = true 
		esta_no_celular() 
	get_tree().paused = false 

func _on_jogar_btn_pressed() -> void: # reseta o jogo e manda para a cena do jogo
	GameManager.resetar_jogo()
	if GameManager.tocar_som:
		som_selecionar.play()
		await get_tree().create_timer(0.2).timeout
	get_tree().change_scene_to_file("res://levels/level_um.tscn")
func _on_quitar_btn_pressed() -> void: # quita do jogo 
	if GameManager.tocar_som:
		som_selecionar.play()
		await get_tree().create_timer(0.2).timeout
	get_tree().quit()

func _unhandled_input(event: InputEvent) -> void: # caso aperte  enter(ui_accept) ele já pressiona o botao, seria tipo o focus 
	if event.is_action_pressed("ui_accept"): 
		_on_jogar_btn_pressed()
func so_por_causa_do_animation(): #Vou chamar essa funcao no animation o highscore, pq se não ele não atualiza
	highscore.text = "RECORDE: %04d" % GameManager.highscore


func _on_opcoes_pressed() -> void: #vai para opçoes
	if GameManager.tocar_som:
		som_selecionar.play()
	GameManager.veio_pelo_menu = true
	get_tree().change_scene_to_file("res://menus/opcoes.tscn")

func esta_no_celular(): # esconde tudo se for  celular e muda a label p
	comandos.visible = false
	comandos_2.global_position = Vector2(0.0, 1757.0)
	comandos_2.text = "CONTROLES: CLIQUE NO CANTO INFERIOR DA ESQUERDA PARA ANDAR PARA ESQUERDA, NO CANTO INFERIOR DA DIREITA PARA ANDAR PARA DIREITA"
	comandos_3.visible = false
