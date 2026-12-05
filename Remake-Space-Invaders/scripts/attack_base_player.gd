extends attack_base
@onready var sprite_xbesta: Sprite2D = $sprite_xbesta
@onready var sprite_nave: Sprite2D = $sprite_nave

var sprite_inicial := 0

func _ready() -> void:
	super._ready() #herda o ready da class
	mudando_sprite()# chama assim que nasce na cena 
	sprite_inicial = GameManager.horda_atual # salva a horda atual para comparar depois

func _physics_process(delta: float) -> void:
	super._physics_process(delta)#herda da class
	if sprite_inicial != GameManager.horda_atual: #compara 
		mudando_sprite()# muda 

func mudando_sprite():
	sprite_inicial = GameManager.horda_atual # atualiza o inicial agora, para não chamar toda hora
	match  sprite_inicial:  
		1: 
			sprite_nave.texture = sprite_nave.texture 
		2: 
			sprite_nave.texture  = sprite_xbesta.texture # aqui só muda o tiro  da besta, então deixei assim. 
			sprite_nave.hframes = sprite_xbesta.hframes
			sprite_nave.vframes = sprite_xbesta.vframes
		3: 
			sprite_nave.texture  = sprite_nave.texture 
