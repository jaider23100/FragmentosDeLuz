class_name HumoSombra
extends CPUParticles2D
## Partículas de sombra que suelta un enemigo al ser vencido (HU-29). Se emiten una vez y el nodo
## se borra solo al terminar.


func _ready() -> void:
	finished.connect(queue_free)
	restart()
