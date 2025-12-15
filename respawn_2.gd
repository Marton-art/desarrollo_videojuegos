extends Area2D

var escena_reiniciandose = false

func _ready():
	body_entered.connect(_on_body_entered)
	
	$ReiniciarTimer.timeout.connect(_on_reiniciar_timer_timeout)


# Función que se ejecuta cuando un cuerpo de física entra en el área
func _on_body_entered(body: Node2D):
	# Asegúrate de que el cuerpo que entró es tu personaje (CharacterBody2D)
	if body is CharacterBody2D and not escena_reiniciandose:
		escena_reiniciandose = true 
		
		# Opcional: Desactiva el control del personaje para evitar movimientos erráticos
		body.set_process(false)
		body.set_physics_process(false)

		# Inicia el Timer. Esperará 1 segundo.
		$ReiniciarTimer.start(0.1)


# Función que se ejecuta cuando el Timer termina (timeout)
func _on_reiniciar_timer_timeout():
	# 2. SOLUCIÓN AL ERROR DE PARSEO: 
	
	# Obtiene la ruta de la escena actual y la recarga.
	var escena_actual = get_tree().current_scene.scene_file_path
	get_tree().change_scene_to_file(escena_actual)
