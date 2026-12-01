extends  Area2D
@export var textura_bloco: Texture2D 
@onready var sprite: Sprite2D = $sprite
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	if textura_bloco != null:
		sprite.texture = textura_bloco

func receber_dano(_dano: int = 1) -> void:
	sprite.visible = false
	collision_shape_2d.set_deferred("disabled", true)
	remove_from_group("escudos")

func _physics_process(_delta: float) -> void:
	if GameManager.passou_de_fase:
		sprite.visible = true
		collision_shape_2d.set_deferred("disabled", false)
		if not is_in_group("escudos"):
			add_to_group("escudos")
