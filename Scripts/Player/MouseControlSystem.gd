extends Container
class_name MouseControlSystem
@onready var centre_reticle: Sprite2D = $CentreReticle
@onready var mouse_pointer: Sprite2D = $"../MousePointer"

var mouse_control_toggle:bool = true
var is_controllable:bool = true

#@export var mouse_curve: Curve
@export var mouse_sensitivity_x: float = 0.002
@export var mouse_sensitivity_y: float = 0.002

@export var mouse_input:Vector2 = Vector2.ZERO

const MOUSE_DIST = 150.0;


func _ready():
	mouse_pointer.set_position(self.position)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED_HIDDEN)
	pass


func handle_mouse_control():
	if (is_controllable):
		# toggle mouse control
		if (Input.is_action_just_pressed("Mouse Lock Toggle")):
			mouse_control_toggle = !mouse_control_toggle
			print(mouse_control_toggle)
	
		if (mouse_control_toggle):
			Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED_HIDDEN)
			mouse_pointer.show()
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED)
			mouse_pointer.hide()
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED)  
		mouse_pointer.hide()

func _input(event):
	
	# reset values (needed for mouse_control_toggle switch off)
	#mouse_input = Vector2.ZERO
	
	# added condition for mouse control toggle
	handle_mouse_control()
	if event is InputEventMouseMotion && mouse_control_toggle && is_controllable:
		var viewport_transform: Transform2D = get_tree().root.get_final_transform()
		# get relative mouse input
		mouse_input = get_local_mouse_position()
		var mouse_joystick_position = get_local_mouse_position()
		
		
		# rotate the player on the 3D y-axis by mouse x-axis movement (i.e. left and right mouse movement rotates the player left and right)
		# we also need it inverted (hence the -)
		mouse_joystick_position.x = clampf(mouse_joystick_position.x, -MOUSE_DIST, MOUSE_DIST)
		# only rotate head up and down
		mouse_joystick_position.y = clampf(mouse_joystick_position.y, -MOUSE_DIST, MOUSE_DIST)
		
		mouse_input = mouse_joystick_position / MOUSE_DIST
		
		#print("mouse joystick position: " + str(mouse_joystick_position.x) + ", " + str(mouse_joystick_position.y))
		#print("mouse input: " + str(mouse_input.x) + ", " + str(mouse_input.y))

		mouse_pointer.set_position(mouse_joystick_position)
		
	# controller support too
	#added conditions to ensure this condition isn't entered by any other input 
	#e.g. thrust input
	# as that would reset mouse_input
	elif (event != null && is_controllable && (Input.is_action_pressed("Pitch Up") || Input.is_action_pressed("Pitch Down") || Input.is_action_pressed("Roll Left") || Input.is_action_pressed("Roll Right"))):
		var mouse_joystick_position = Vector2.ZERO
		if (Input.is_action_pressed("Pitch Up")):
			mouse_joystick_position.y = Input.get_action_strength("Pitch Up")
		
		if (Input.is_action_pressed("Pitch Down")):
			mouse_joystick_position.y  = -Input.get_action_strength("Pitch Down")
			
		if (Input.is_action_pressed("Roll Left")):
			mouse_joystick_position.x  = -Input.get_action_strength("Roll Left")
		
		if (Input.is_action_pressed("Roll Right")):
			mouse_joystick_position.x  = Input.get_action_strength("Roll Right")
		
		mouse_input = mouse_joystick_position	
		mouse_joystick_position = mouse_joystick_position * MOUSE_DIST
		mouse_pointer.set_position(mouse_joystick_position)
		
	#print("controller position: " + str(mouse_joystick_position.x) + ", " + str(mouse_joystick_position.y))
	#print("controller input: " + str(mouse_input.x) + ", " + str(mouse_input.y))	

		
