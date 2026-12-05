extends CanvasLayer
#fiz um script so para isso kaksak
func _ready() -> void:
	$AudioStreamPlayer2D.play()
func _physics_process(delta: float) -> void:
	if GameManager.tocar_som:
		$AudioStreamPlayer2D.volume_db = 0
	else:
		$AudioStreamPlayer2D.volume_db = -80
