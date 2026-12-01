extends Area2D
class_name boss # O dragao é o base, pq foi o primeiro que eu criei 

@export var velocidade := 180.0
@export var altura_y := 150.0 # Posição na tela 
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var valor: Label = $valor


var direcao := 1
var margem_fora_tela := 60.0
var morreu := false
var pontos := sortear_pontos()
func _ready() -> void:
	var largura_tela := get_viewport_rect().size.x
	# direita -1 , esquerda 1
	direcao = 1 if randf() > 0.5 else -1
	valor.text = "%03d" % pontos
	if direcao == 1:
		global_position = Vector2(-margem_fora_tela, altura_y)
	else:
		global_position = Vector2(largura_tela + margem_fora_tela, altura_y)

func _physics_process(delta: float) -> void:
	if morreu or get_tree().paused:
		return
	if GameManager.passou_de_fase: # Mata quando passar a fase 
		queue_free()
	position.x += direcao * velocidade * delta

	var largura_tela := get_viewport_rect().size.x
	# Se saiuda tela some sem dar ponto
	if (direcao == 1 and global_position.x > largura_tela + margem_fora_tela) or \
	   (direcao == -1 and global_position.x < -margem_fora_tela):
		queue_free()
		
func sortear_pontos() -> int:
	var numeros := [50, 100, 150, 300]
	return numeros.pick_random()
	
func receber_dano(_dano: int = 1) -> void:
	if morreu:
		return
	morreu = true
	collision_shape_2d.set_deferred("disabled", true)
	GameManager.adicionar_pontos(pontos)
	if animation_player.has_animation("explosao "):
		animation_player.play("explosao ")
		await animation_player.animation_finished
	queue_free()
