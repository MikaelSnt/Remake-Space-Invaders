extends Control

@onready var valor_pontu: Label = $VBoxContainer/pontuacao/valor_pontu
@onready var reset_bnt: Button = $VBoxContainer/reset_bnt
@onready var som_selecionar: AudioStreamPlayer2D = $som_selecionar


func _ready() -> void:
	get_tree().paused = false
	valor_pontu.text = " %04d" % GameManager.pontuacao # mostra a pontuação
	reset_bnt.grab_focus() # faz com que ele fique focado, assim apertando enter por exemplo ele já funciona 

func _on_reset_bnt_pressed() -> void:
	if GameManager.tocar_som:# só toca se o som tiver ligado 
		som_selecionar.play()
		await get_tree().create_timer(0.2).timeout # atrasa para não cortar o som   
	GameManager.resetar_jogo()  #resetar jogo já tem a mudança de cena nele 

func _on_voltar_menu_pressed() -> void: # mesma coisa, porem para o menu inicial 
	if GameManager.tocar_som:
		som_selecionar.play()
		await get_tree().create_timer(0.2).timeout
	get_tree().change_scene_to_file("res://menus/menu_inicial.tscn")

func _on_quit_pressed() -> void: # para sair do jogo
	if GameManager.tocar_som:
		som_selecionar.play()
		await get_tree().create_timer(0.2).timeout
	get_tree().quit()
