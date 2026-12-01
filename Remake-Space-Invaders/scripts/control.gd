extends Control

@onready var valor_pontu: Label = $VBoxContainer/pontuacao/valor_pontu
@onready var reset_bnt: Button = $VBoxContainer/reset_bnt


func _ready() -> void:
	get_tree().paused = false
	valor_pontu.text = " %04d" % GameManager.pontuacao
	reset_bnt.grab_focus() 

func _on_reset_bnt_pressed() -> void:
	GameManager.resetar_jogo()


func _on_voltar_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://menus/menu_inicial.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()
