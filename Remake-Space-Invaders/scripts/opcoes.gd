extends Control

@onready var toogle_som: CheckButton = $som/toogle_som
@onready var toogle_musica: CheckButton = $musica/toogle_musica
@onready var som_selecionar: AudioStreamPlayer2D = $som_selecionar
@onready var icone_som = $som
@onready var icone_musica = $musica
@onready var voltar_jogo: Button = $voltar_jogo

func _ready() -> void: # atualiza os icones e verifica se veio pelo menu para deixar o voltar_jogo invisivel 
	toogle_musica.button_pressed = GameManager.tocar_musica
	toogle_som.button_pressed = GameManager.tocar_som
	if GameManager.veio_pelo_menu:
		voltar_jogo.visible = false
	else:
		voltar_jogo.visible = true
	atualizar_visual_icones()
func atualizar_visual_icones() -> void: # atualiza tudo e muda  cor caso esteja desligado 
	if GameManager.tocar_som:
		icone_som.modulate = Color.WHITE
	else:
		icone_som.modulate = Color(0.6, 0.6, 0.6, 1.0)

	if GameManager.tocar_musica:
		icone_musica.modulate = Color.WHITE
	else:
		icone_musica.modulate = Color(0.6, 0.6, 0.6, 1.0)

func _on_toogle_musica_toggled(toggled_on: bool) -> void: 
	GameManager.tocar_musica = toggled_on
	atualizar_visual_icones()
	if GameManager.tocar_som:
		som_selecionar.play()

func _on_toogle_som_toggled(toggled_on: bool) -> void:
	GameManager.tocar_som = toggled_on
	atualizar_visual_icones()
	if GameManager.tocar_som:
		som_selecionar.play()

func _on_som_pressed() -> void:
	if GameManager.tocar_som:
		GameManager.tocar_som = false
	else:
		GameManager.tocar_som = true

	toogle_som.button_pressed = GameManager.tocar_som
	atualizar_visual_icones()
	if GameManager.tocar_som:
		som_selecionar.play()

func _on_musica_pressed() -> void:
	if GameManager.tocar_musica:
		GameManager.tocar_musica = false
	else:
		GameManager.tocar_musica = true

	toogle_musica.button_pressed = GameManager.tocar_musica
	atualizar_visual_icones()
	if GameManager.tocar_som:
		som_selecionar.play()

func _on_voltar_jogo_pressed() -> void: # despausa o jogo e se apaga 
	if GameManager.tocar_som:
		som_selecionar.play()
		await get_tree().create_timer(0.2, true).timeout
	get_tree().paused = false
	queue_free()

func _on_voltar_pressed() -> void: # troca a cena e salva os dados 
	if GameManager.tocar_som:
		som_selecionar.play()
		await get_tree().create_timer(0.2, true).timeout
	GameManager.salvar_dados()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://menus/menu_inicial.tscn")
