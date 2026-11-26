@tool
extends Node3D
class_name Star
@export var star_atmosphere: Node3D

@export var radius:float = 100.0:
	set(val):
			radius = val
			scale = Vector3(val, val, val)
			set_star_atmosphere(val)
			

# Called when the node enters the scene tree for the first time.
func _ready():
	scale = Vector3(radius, radius, radius)
	set_star_atmosphere(radius)

func set_star_atmosphere(radius:int):
	if (star_atmosphere != null):
		star_atmosphere.atmosphere_height = radius
	
