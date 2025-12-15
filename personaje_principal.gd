extends CharacterBody2D


# -----------------------------------------------
# CONSTANTES Y VARIABLES BASE
# -----------------------------------------------
const SPEED = 150.0
const JUMP_VELOCITY = -300.0
const MAX_JUMPS = 2
var jumps_left = MAX_JUMPS
@onready var animated_sprite = $AnimatedSprite2D

# -----------------------------------------------
# VARIABLES DE VIDAS Y DAÑO (AHORA GLOBALES)
# -----------------------------------------------
# La lógica de vidas reside en Global.gd
var is_dead = false # Se mantiene como flag local de transición

# -----------------------------------------------
# VARIABLES DE AGARRE (EXISTENTES)
# -----------------------------------------------
@onready var punto_agarre: Marker2D = $Marker2D
var caja_cercana: RigidBody2D = null
var caja_cargada: RigidBody2D = null
var joint: PinJoint2D = null


func get_project_gravity() -> float:
	return ProjectSettings.get_setting("physics/2d/default_gravity")


# -----------------------------------------------
# FUNCIÓN: INICIALIZACIÓN
# -----------------------------------------------
func _ready():
	# Emitimos la señal inicial desde Global.gd
	Global.lives_changed.emit(Global.current_lives)
	is_dead = false


func _physics_process(delta: float) -> void:
	# -----------------------------------------------
	# MOVIMIENTO Y ANIMACIONES (EXISTENTES)
	# -----------------------------------------------
	if not is_on_floor():
		velocity += Vector2(0, get_project_gravity() * delta)
	else:
		jumps_left = MAX_JUMPS
		
	if Input.is_action_just_pressed("jump") and jumps_left > 0:
		velocity.y = JUMP_VELOCITY
		jumps_left -= 1
		
	var direction := Input.get_axis("izquierda", "derecha")
	if direction:
		velocity.x = direction * SPEED
		animated_sprite.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	

	if not is_on_floor():
		if velocity.y < 0:
			animated_sprite.play("jump")
		else:
			animated_sprite.play("fall")
	
	else:
		if velocity.x != 0:
			animated_sprite.play("run")
		else:
			animated_sprite.play("idle")
			
	# -----------------------------------------------
	# INTERACCIÓN (EXISTENTE)
	# -----------------------------------------------
	if Input.is_action_just_pressed("interact"):
		if caja_cargada:
			soltar_caja()
		elif caja_cercana:
			agarrar_caja(caja_cercana)

	move_and_slide()


# -----------------------------------------------
# FUNCIÓN DE GESTIÓN DE DAÑO (IMPLEMENTACIÓN CON GLOBAL.GD)
# -----------------------------------------------
func take_damage() -> void:
	if is_dead:
		return
		
	is_dead = true
	# Bloquear la detección de colisiones inmediatamente
	set_collision_mask_value(1, false)
	
	Global.current_lives -= 1
	Global.lives_changed.emit(Global.current_lives)
	
	if Global.current_lives <= 0:
		print("GAME OVER. Reiniciando el bucle narrativo.")
		Global.reset_lives()
		get_tree().reload_current_scene()
	else:
		print("Daño recibido. Vidas restantes: " + str(Global.current_lives))
		get_tree().reload_current_scene()


# -----------------------------------------------
# FUNCIONES DE AGARRE (EXISTENTES)
# -----------------------------------------------
func agarrar_caja(caja_a_cargar: RigidBody2D):
	caja_cargada = caja_a_cargar
	
	joint = PinJoint2D.new()
	
	punto_agarre.add_child(joint)

	joint.node_a = get_path()
	joint.node_b = caja_cargada.get_path()
	
	joint.position = Vector2.ZERO
	
	caja_cargada.lock_rotation = true
	caja_cargada.gravity_scale = 0.0
	
	set_collision_mask_value(1, false)
	
	caja_cercana = null

func soltar_caja():
	if joint and is_instance_valid(caja_cargada):
		
		set_collision_mask_value(1, true)
		
		joint.queue_free()
		

		caja_cargada.lock_rotation = false
		caja_cargada.gravity_scale = 1.0
		

		caja_cargada = null
		joint = null
	

	elif joint:
		joint.queue_free()
		joint = null
		caja_cargada = null


# -----------------------------------------------
# GESTIÓN DE ÁREAS Y OBJETOS (EXISTENTE)
# -----------------------------------------------
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is RigidBody2D and body.name.to_lower() == "caja_slime":
		caja_cercana = body


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == caja_cercana:
		caja_cercana = null


# -----------------------------------------------
# FUNCIÓN DE COLISIÓN CON ÁREAS (USANDO MÉTODO SEGURO DE CAMBIO DE NIVEL)
# -----------------------------------------------
func _on_area_2d_area_entered(area: Area2D) -> void:

	# 1. Lógica de DAÑO (usa take_damage que ahora llama a Global)
	if area.is_in_group("hazard"):
		print("DEBUG: Área de daño detectada.")
		take_damage()
		
	# 2. Lógica para cambio de nivel
	elif area.name == "Area2D2" or area.name == "CambioNivel":
		
		if not is_dead:
			is_dead = true
			set_collision_mask_value(1, false) # Bloquea más colisiones
			set_process(false) # Detiene _process
			set_physics_process(false) # Detiene _physics_process
			
			print("DEBUG: Colisión con Area de Cambio de Nivel detectada. Iniciando transición segura.")
			
			# 🚨 CAMBIO CRÍTICO: Usamos el método 'load' para evitar errores de ruta
			var next_scene_packed = load("res://nivel_2_v2.tscn") 
			
			if next_scene_packed:
				# Si la carga fue exitosa (ruta correcta), cambiamos la escena
				get_tree().change_scene_to_packed(next_scene_packed)
			else:
				# Si falla (Error 3), el personaje queda detenido pero no crashea
				print("!!! ERROR CRÍTICO: NO SE PUDO CARGAR nivel_2.tscn. REVISE LA RUTA Y NOMBRE DEL ARCHIVO !!!")
