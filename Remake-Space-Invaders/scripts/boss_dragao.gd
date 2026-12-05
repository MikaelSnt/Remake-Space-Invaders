extends Area2D
class_name boss # O dragao é o base, pq foi o primeiro que eu criei 

@export var velocidade := 180.0
@export var altura_y := 150.0 # Posição na tela 
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var valor: Label = $valor


var direcao := 1
var margem_fora_tela := 60.0 # para ele nasce e sumir fora da tela 
var morreu := false
var pontos := 0 
func _ready() -> void:
	var largura_tela := get_viewport_rect().size.x
	pontos = sortear_pontos() # sorteia os pontos assim que o boss entra na cena
	valor.text = "%03d" % pontos # Coloca uma label com os pontos do boss, mas eu provavelmente vou tirar isso
	direcao = 1 if randf() > 0.5 else -1 # sorteia de qual lado ele vai passar na tela
	if direcao == 1:
		global_position = Vector2(-margem_fora_tela, altura_y) # começa fora da tela pela esquerda indo para a direita
	else:
		global_position = Vector2(largura_tela + margem_fora_tela, altura_y) # faz o contrario 

func _physics_process(delta: float) -> void:
	if morreu or get_tree().paused:# para o movimento se já morreu ou se o jogo estiver pausado
		return
	if GameManager.passou_de_fase: # Mata quando passar a fase 
		queue_free()
	position.x += direcao * velocidade * delta # move 

	var largura_tela := get_viewport_rect().size.x # atualiza a largura da tela para checar o limite
	if (direcao == 1 and global_position.x > largura_tela + margem_fora_tela) or \
	   (direcao == -1 and global_position.x < -margem_fora_tela): # Se sair da tela some sem da ponto
		queue_free()
		
func sortear_pontos() -> int:
	var numeros := [50, 100, 150, 300] # Numeros do sorteio
	return numeros.pick_random() # pega um aleatorio
	
func receber_dano(_dano: int = 1) -> void:
	if morreu: # já começou a morrer, nao toma mais dano 
		return
	morreu = true
	collision_shape_2d.set_deferred("disabled", true) # desativa a colisão 
	GameManager.adicionar_pontos(pontos) # adiciona os pontos a label de pontuação do hud  e salva tbm 
	if animation_player.has_animation("explosao "): # anima a morte e mata 
		animation_player.play("explosao ")
		await animation_player.animation_finished
	queue_free() 
