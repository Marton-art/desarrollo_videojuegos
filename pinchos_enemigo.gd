extends Sprite2D # El nodo principal debe ser Area2D para la señal 'body_entered'

# -----------------------------------------------
# CONSTANTES
# -----------------------------------------------
# Puedes mantener esta constante, aunque no se usará en la llamada.
const DAMAGE_AMOUNT: int = 10 

# -----------------------------------------------
# REFERENCIAS
# -----------------------------------------------
# Si el script está adjunto al nodo Area2D, no necesitas @onready var damage_area.
# Si está adjunto al Sprite2D (como muestra tu escena), usa la referencia:
# @onready var damage_area: Area2D = $Area2D 


# -----------------------------------------------
# FUNCIÓN: INICIALIZACIÓN
# -----------------------------------------------
func _ready() -> void:
	# 1. Obtenemos una referencia al nodo Area2D hijo
	var damage_area = $Area2D # Asume que Area2D es un nodo hijo (si el script está en Sprite2D)
	
	# 2. Conectamos la señal 'body_entered'
	if damage_area:
		# Asegúrate de conectar la señal si no lo hiciste en el editor
		damage_area.connect("body_entered", _on_area_2d_body_entered)


# -----------------------------------------------
# FUNCIÓN: COLISIÓN CON CUERPOS FÍSICOS (Jugador)
# -----------------------------------------------
func _on_area_2d_body_entered(body: Node2D) -> void:
	# 1. Verificamos si el 'body' (el objeto que colisionó) es el jugador.
	if body.is_in_group("player"):
		
		# 2. Verificamos si el objeto tiene la función para recibir daño
		if body.has_method("take_damage"):
			
			# 3. InfliGimos el daño: ¡CORRECCIÓN! Llamamos SIN argumentos (vacío)
			# Esto coincide con la definición en personaje_principal.gd: func take_damage() -> void:
			body.take_damage()
			
			# 4. Opcional: Destruir el objeto dañino si solo debe usarse una vez
			queue_free()
