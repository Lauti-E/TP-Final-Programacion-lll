extends Control


func Jugar():
	get_tree().change_scene_to_file("res://Escenas/Game.tscn")

func Controles():
	get_tree().change_scene_to_file("res://Escenas/Controles.tscn")

func Salir():
	get_tree().quit()
