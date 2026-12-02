extends CanvasLayer

@export var tex_tiro_forte: Texture2D
@export var tex_tiro_duplo: Texture2D
@export var tex_velocidade: Texture2D

#Referencias
@onready var valor_pontos: Label = $texto_Pontos/valor_pontos
@onready var valor_vidas: Label = $texto_Vidas/valor_vidas
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var vida_sprite: Sprite2D = $AnimationPlayer/vida_sprite
@onready var vida_sprite_2: Sprite2D = $AnimationPlayer/vida_sprite2
@onready var vida_sprite_3: Sprite2D = $AnimationPlayer/vida_sprite3
@onready var submarino: Sprite2D = $submarino
@onready var xbesta: Sprite2D = $xbesta
@onready var nave: Sprite2D = $nave
@onready var powerup_tempo: Label = $powerup_tempo
@onready var icone: TextureRect = $power_icone/icone

@onready var esquerda: TouchScreenButton = $esquerda
@onready var direita: TouchScreenButton = $direita
@onready var atirar: TouchScreenButton = $atirar

var vida_inicial := 0
var sprite_inicial := 0
func _ready() -> void:
	vida_inicial = GameManager.vidas
	mudando_sprite()
func _process(_delta: float) -> void:
	valor_pontos.text = "%04d" % GameManager.pontuacao # O nome vai ser o que ta escrito ai, la é so para ter uma noçao 
	valor_vidas.text = "%d" % GameManager.vidas
	power_ups()
	if sprite_inicial != GameManager.horda_atual:
		mudando_sprite()
	if GameManager.vidas != vida_inicial:
		vida_inicial = GameManager.vidas
		perde_vida()
func perde_vida():
	mudando_sprite()
	match GameManager.vidas: # é um switch/case de Progamacao C da para usar para fzr os boss mudar de fase tambem 
		3:
			animation_player.play("dano")
		2:
			animation_player.play("dano_um")
		1:
			animation_player.play("dano_dois")
		_:
			animation_player.play("dano_tres")
func mudando_sprite():
	sprite_inicial = GameManager.horda_atual
	var origem: Sprite2D = submarino
	match  sprite_inicial:
		1: 
			origem = submarino
		2: 
			origem = xbesta
		3: 
			origem = nave
	for icone in [vida_sprite, vida_sprite_2, vida_sprite_3]:
		copiar_tudo(icone, origem)
func copiar_tudo(destino: Sprite2D, origem: Sprite2D) -> void:
	destino.texture = origem.texture
	destino.hframes = origem.hframes
	destino.vframes = origem.vframes
	destino.frame = origem.frame
	destino.region_enabled = origem.region_enabled
	destino.region_rect = origem.region_rect
	destino.scale = origem.scale
func power_ups():
	if GameManager.tempo_powerups > 0.0 and GameManager.icone_power != -1:
		icone.visible = true
		powerup_tempo.visible = true
		powerup_tempo.text = "TEMPO: %.1fs" % GameManager.tempo_powerups
		match GameManager.icone_power:
			0:
				icone.texture = tex_tiro_forte
			1:
				icone.texture = tex_tiro_duplo
			2:
				icone.texture = tex_velocidade
	else:
		icone.visible = false
		powerup_tempo.visible = false
