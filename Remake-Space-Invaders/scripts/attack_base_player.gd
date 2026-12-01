extends attack_base
@onready var sprite_xbesta: Sprite2D = $sprite_xbesta
@onready var sprite_nave: Sprite2D = $sprite_nave


var sprite_inicial := 0
func _ready() -> void:
	super._ready()
	mudando_sprite()
	sprite_inicial = GameManager.horda_atual
func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if sprite_inicial != GameManager.horda_atual:
		mudando_sprite()
func mudando_sprite():
	sprite_inicial = GameManager.horda_atual
	match  sprite_inicial:
		1: 
			sprite_nave.texture = sprite_nave.texture 
		2: 
			sprite_nave.texture  = sprite_xbesta.texture
			sprite_nave.hframes = sprite_xbesta.hframes
			sprite_nave.vframes = sprite_xbesta.vframes
		3: 
			sprite_nave.texture  = sprite_nave.texture 
