extends Control
@onready var jogar_btn: Button = $jogar_btn
@onready var quitar_btn: Button = $quitar_btn
@onready var highscore: Label = $highscore

func _ready() -> void:
	if OS.has_feature("mobile"): #Se for um celular 
		GameManager.esta_no_celular = true
	get_tree().paused = false
	highscore.text = "RECORDE: %04d" % GameManager.highscore

func _on_jogar_btn_pressed() -> void:
	GameManager.resetar_jogo()
	get_tree().change_scene_to_file("res://levels/level_um.tscn")
func _on_quitar_btn_pressed() -> void:
	get_tree().quit()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"): 
		_on_jogar_btn_pressed()
