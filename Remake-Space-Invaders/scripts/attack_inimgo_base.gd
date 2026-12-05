extends attack_base
@export var sprites: Array[Sprite2D] = [] 
@onready var sprite_tiro: Sprite2D = $sprite_tiro
@export var sou_inimigo := 0
func _ready() -> void:
	super._ready()#herda o ready da class
	direcao = 1 
func mudando_sprite():#Troca os sprites de tiro do inimigo, pelo numero que fica em sou_inimigo
	sprite_tiro.texture = sprites[sou_inimigo].texture
	sprite_tiro.hframes =  sprites[sou_inimigo].hframes
	sprite_tiro.vframes =  sprites[sou_inimigo].vframes
	sprite_tiro.frame =  sprites[sou_inimigo].frame
	sprite_tiro.region_enabled =  sprites[sou_inimigo].region_enabled
	sprite_tiro.region_rect =  sprites[sou_inimigo].region_rect
	sprite_tiro.scale =  sprites[sou_inimigo].scale
#Fiz para tirar o erro, não tirou, mas já ta aqui vai ficar 
