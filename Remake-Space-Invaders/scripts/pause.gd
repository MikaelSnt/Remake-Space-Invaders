extends Control
@onready var continuar: Button = $organizacao/Continuar
@onready var opcoes: Button = $organizacao/Opcoes
@onready var menu: Button = $organizacao/Menu
@onready var som_selecionar: AudioStreamPlayer2D = $"../som_selecionar"
const cena_opcoes := preload("res://menus/opcoes.tscn")

func _ready() -> void:
	visible = true
func _on_continuar_pressed() -> void: # despausa e se apaga 
	if GameManager.tocar_som:
		som_selecionar.play()
		await get_tree().create_timer(0.2).timeout	
	visible = false
	get_tree().paused = false

func _on_opcoes_pressed() -> void: # chama opçoes e diz que nao veio pelo menu para liberar o botao de voltar
	if GameManager.tocar_som:
		som_selecionar.play()
	GameManager.veio_pelo_menu = false
	var ini = cena_opcoes.instantiate()
	get_tree().paused = true
	queue_free()
	get_tree().current_scene.call_deferred("add_child", ini)


func _on_menu_pressed() -> void: # volta para o menu
	if GameManager.tocar_som:
		som_selecionar.play()
		await get_tree().create_timer(0.2).timeout
	get_tree().paused = false
	get_tree().change_scene_to_file("res://menus/menu_inicial.tscn")
