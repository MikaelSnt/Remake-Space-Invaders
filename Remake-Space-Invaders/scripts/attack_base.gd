extends Area2D
class_name attack_base
@export_group("Dano e Movimento") # Deixar mais bonito 
@export var velocidade: float = 500.0
@export var dano: int = 1
@export var direcao: int  =  -1 # 1 = baixo , -1 = cima pq no godot o y cresce para baixo ai fica trocado assim 
@export var perfuracoes: int = 0  

var inimigos_atingidos: Array[Node2D] = [] # Para nao pegar o mesmo inimigo duas vezes 

func _ready() -> void:# conectando por aqui, pq não é uma cena
	area_entered.connect(_on_area_entered) # conectando area
	body_entered.connect(_on_body_entered)# conectando body
	
func _physics_process(delta: float) -> void:
	position.y += direcao * velocidade * delta #Só y pq o x vai ser o proprio player movendo que vai mudar ele 
func _on_area_entered(area: Area2D) -> void: # Para dar dano nos inimigos
	if area.is_in_group("inimigo") or area.is_in_group("escudos"): # Cata os que estao no grupo inimigo e escudos
		if area in inimigos_atingidos: # Ignora se este inimigo já tomou o tiro
			return
		inimigos_atingidos.append(area)# Coloca no array
		area.receber_dano(dano)# Recebe dano e passa o dano que é 1
		if area.is_in_group("inimigo") and perfuracoes > 0: # Se é inimigo e ainda tem perfuraçao restante, ele vara 1 inmigo aqui
			perfuracoes -= 1 # tira uma perfuraçao, ai no codigo da nave, quando chamar o tiro forte, ele define como 1 a perfuraçao
		else:
			queue_free() # se já passou o primeiro inimigo, ele some quando mata o segundo ou quando pegar em um escudo.
	if area.is_in_group("limites_tela") or area.is_in_group("tiros") : # apaga se bater em outros tiros ou nos limites da tela
		if area.is_in_group("tiros") and perfuracoes > 0: # se bater em  outro tiro e tiver pefurações ainda ele retorna sem destruir  
			return
		queue_free()

func _on_body_entered(body: Node2D) -> void:#Para inimigos que atiram 
	if body.is_in_group("player"): #se tiver do grupo player 
			body.receber_dano_player(dano) # da dano e dps apaga o tiro 
			queue_free()
