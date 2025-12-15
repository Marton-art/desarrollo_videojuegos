# Global.gd (Script de Autoload para datos persistentes)

extends Node

# ----------------------------------------------------
# 1. VARIABLES GLOBALES DE JUEGO (PERSISTEN)
# ----------------------------------------------------
const MAX_LIVES = 3
var current_lives = MAX_LIVES

# Señal Global: Se emitirá cuando las vidas cambien
signal lives_changed(new_lives)

# ----------------------------------------------------
# 2. FUNCIONES GLOBALES
# ----------------------------------------------------

# Función para reiniciar las vidas después de un "Game Over"
func reset_lives():
	current_lives = MAX_LIVES
	lives_changed.emit(current_lives)

# Función que puedes usar para cambiar de nivel de forma segura
func change_level(path_to_scene: String):
	var error = get_tree().change_scene_to_file(path_to_scene)
	if error != OK:
		print("ERROR al cambiar de escena: ", error)
