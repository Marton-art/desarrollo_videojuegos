extends Area2D

var escena_reiniciandose = false
const RUTA_NIVEL_SIGUIENTE = "res://nivel_4.tscn" 

func _ready():
	body_entered.connect(_on_body_entered)
	$CambioNivelTimer.timeout.connect(_on_cambio_nivel_timer_timeout)


func _on_body_entered(body: Node2D):
	if body is CharacterBody2D and not escena_reiniciandose:
		escena_reiniciandose = true 
		
		body.set_process(false)
		body.set_physics_process(false)
		$CambioNivelTimer.start(0.01)

# FUNCIÓN MODIFICADA: Cambia de escena
func _on_cambio_nivel_timer_timeout():
	var error = get_tree().change_scene_to_file(RUTA_NIVEL_SIGUIENTE)
	if error != OK:
		print("ERROR al cambiar de escena: ", error)
