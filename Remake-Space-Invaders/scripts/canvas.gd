extends CanvasLayer

@export var tex_tiro_forte: Texture2D
@export var tex_tiro_duplo: Texture2D
@export var tex_velocidade: Texture2D
@export var tex_invuneravel: Texture2D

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
@onready var pausar: TouchScreenButton = $pausar


var vida_inicial := 0
var sprite_inicial := 0
func _ready() -> void:
	if GameManager.esta_no_celular: # só mostra o botão de pause se tiver no celular 
		pausar.visible = true
	else:
		pausar.visible = false
	vida_inicial = GameManager.vidas # salva as vidas quando entra na cena 
	mudando_sprite() #muda 
func _process(_delta: float) -> void:
	valor_pontos.text = "%04d" % GameManager.pontuacao # O nome vai ser o que ta escrito ai, la é so para ter uma noçao 
	valor_vidas.text = "%d" % GameManager.vidas  # atualiza vida
	power_ups() # chama 
	if sprite_inicial != GameManager.horda_atual: # se mudou a horda ele troca os sprites 
		mudando_sprite()
	if GameManager.vidas != vida_inicial: # diminui a vida se ela não for igual a do começo
		vida_inicial = GameManager.vidas # atualiza quantos tem 
		perde_vida()
func perde_vida():
	mudando_sprite() # so para ter ctz que vai ser o certo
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
	sprite_inicial = GameManager.horda_atual # so para garantir 
	var origem: Sprite2D = submarino # em teoria ele seria o primeiro 
	match GameManager.horda_atual:
		1: 
			origem = submarino
		2: 
			origem = xbesta
		3: 
			origem = nave
	for icone in [vida_sprite, vida_sprite_2, vida_sprite_3]: # passa em todos os sprites de vida no HUD
		copiar_tudo(icone, origem) # copia textura, recorte e escala do sprite da fase atual
func copiar_tudo(destino: Sprite2D, origem: Sprite2D) -> void:
	destino.texture = origem.texture
	destino.hframes = origem.hframes
	destino.vframes = origem.vframes
	destino.frame = origem.frame
	destino.region_enabled = origem.region_enabled
	destino.region_rect = origem.region_rect
	destino.scale = origem.scale
func power_ups():
	if GameManager.tempo_powerups > 0.0 and GameManager.icone_power != -1: # só exibe o hud de powerup se tiver tempo e algum icone 
		icone.visible = true # mostra o ícone
		powerup_tempo.visible = true # mostra o powerup
		powerup_tempo.text = "TEMPO: %.1fs" % GameManager.tempo_powerups # atualiza o tempo, com uma casa decimal 
		match GameManager.icone_power:
			0:
				icone.texture = tex_tiro_forte
			1:
				icone.texture = tex_tiro_duplo
			2:
				icone.texture = tex_velocidade
			3:
				icone.texture = tex_invuneravel
	else:
		icone.visible = false # esconde 
		powerup_tempo.visible = false # esconde 
