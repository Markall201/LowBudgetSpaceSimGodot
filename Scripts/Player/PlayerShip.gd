extends RigidBody3D
class_name PlayerShip

@export var current_throttle: float = 0.0
@export var max_throttle: float = 100.0
@export var min_throttle: float = -100.0
@export var throttle_change_rate:float = 50.0

@export var forward_thrust: float = 100.0
@export var up_thrust: float = 50.0
@export var strafe_thrust: float = 50.0

@export var yaw_torque: float = 20.0
@export var pitch_torque: float = 25.0
@export var roll_torque: float = 50.0

@export var current_speed: float

@export var current_boost_amount: float
@export var is_boosting: bool
@export var can_boost: bool
@export var max_boost_amount: float = 5.0
@export var boost_deprecation_rate: float = 2.0
@export var boost_recharge_rate: float = 0.5

@export var boost_multiplier: float = 5

@export var pitch1D: float = 0.0
@export var roll1D: float = 0.0
@export var yaw1D: float = 0.0


#@export var mouse_curve: Curve
@export var mouse_sensitivity_x: float = 0.005
@export var mouse_sensitivity_y: float = 0.005

@export var is_controllable: bool = true
var engines_online: bool = false


# multipliers to scale (down) acceleration and torque rotation
# set to 1 for no effect
var dampener: float = 0.05
var rotation_dampener: float = 0.02

var thrustGlideReduction: float = 0.111

# glides - 3 dimensions to it
# x is horizontal
# y is verty
# z is forward
var glide: Vector3 = Vector3.ZERO

var mouse_control_toggle: bool = true


@onready var weapons_system: WeaponsSystem = $WeaponsSystem
@onready var ship_ui = $"CanvasLayer/Ship UI"

@onready var mouse_control_system: MouseControlSystem = $"CanvasLayer/Ship UI/MouseControlSystem"


@export var is_landing_gear_deployed: bool = true

# when switching ships, inherit the new ship's stats
func set_base_stats_from_ship_model(ship_model:ShipModel):
	forward_thrust = ship_model.forward_thrust
	up_thrust = ship_model.up_thrust
	strafe_thrust = ship_model.strafe_thrust

	yaw_torque = ship_model.yaw_torque
	pitch_torque = ship_model.pitch_torque
	roll_torque = ship_model.roll_torque

	max_boost_amount = ship_model.max_boost_amount
	boost_deprecation_rate = ship_model.boost_deprecation_rate
	boost_recharge_rate = ship_model.boost_deprecation_rate

	boost_multiplier = ship_model.boost_multiplier

# ship hull stats

@export var base_hull: int = 250
@export var base_shielding: int = 150

var ship_model: ShipModel:
	set(val):
		ship_model = val
		# point weapon system to new ship model
		weapons_system.player_ship_model =  val
		set_base_stats_from_ship_model(ship_model)		


# search the child objects for a ShipModel and return it if found
func find_ship_model():
	for child in get_children():
		var ship_model_child := child as ShipModel
		if ship_model_child is ShipModel:
			return ship_model_child
	return null 
	
# functionality to swap ships
# swap the current ShipModel for a new ShipModel
func replace_ship_model(new_ship_model: ShipModel):
	ship_model.queue_free()
	add_child(new_ship_model)
	ship_model = new_ship_model
	
	
# functionality to swap ships
# swap the current ShipModel from an uninstantiated ShipModel scene
func replace_ship_model_from_packed_scene(new_ship_model_scene: PackedScene):
	var new_ship_model:ShipModel = new_ship_model_scene.instantiate()
	replace_ship_model(new_ship_model)

var currently_docked_at :Station = null
var currently_docked_at_pad :HangarLandingPad = null

func dock(pad:HangarLandingPad=null):
	if (pad != null):
		currently_docked_at = pad.parent_station
		currently_docked_at_pad = pad
		print("docked at: " + currently_docked_at.station_name)
	else:
		print("docked")
	power_down()
	
# if we're undocking, tell the station
func undock():
	if (currently_docked_at_pad != null):
		currently_docked_at_pad.ship_undock()
		currently_docked_at_pad = null
	currently_docked_at = null
	

func power_down():
	is_controllable = false
	current_throttle = 0.0
	ship_ui.hide()
	
func power_up():
	is_controllable = true
	current_throttle = 0.0
	ship_ui.show()

# boost tank logic
# (near copy and paste from Unity project)
func handle_boosting(delta):
	# can_boost is controlled by how much boost is in the tank
	# is_boosting is controlled by can_boost and the boost button
	is_boosting = (Input.is_action_pressed("Boost") && can_boost && is_controllable)
	#print("boost amount:" + str(current_boost_amount))
	# when boosting, it can keep boosting until empty tank
	if (is_boosting && (current_boost_amount)> 0):
		current_boost_amount -= boost_deprecation_rate * delta
		can_boost = true

			
		
	else:
		can_boost = false
		if (current_boost_amount < max_boost_amount):
			current_boost_amount += boost_recharge_rate * delta
		
		# if tank drained, must have a minimum amount (one second's worth of boost) in the tank to reatart boosting
		if (!can_boost && current_boost_amount - boost_deprecation_rate >= 0):
			can_boost = true
				
				
func handle_throttle(delta):
	# if positive thrust (and not max already)
	if (Input.is_action_pressed("Throttle Up") && current_throttle < max_throttle && is_controllable):
				# increase throttle
				current_throttle += (throttle_change_rate * delta)
				#print(current_throttle)
				
	# if negative thrust but not min
	elif (Input.is_action_pressed("Throttle Down") && current_throttle > min_throttle && is_controllable):
				current_throttle -= (throttle_change_rate * delta)
				#print(current_throttle)
	if Input.is_action_pressed("Throttle Zero"):
		current_throttle = 0.0
				
var mouse_input:Vector2 = Vector2.ZERO
				
				
				

func handle_mouse_input():
	mouse_input = mouse_control_system.mouse_input
	roll1D = -mouse_input.x
	# only pitch ship up and down
	pitch1D = -mouse_input.y

				
func _input(event):
	# switched to new mouse mode so this isn't necessary
	# reset values
	# mouse input is handled by the MouseControlSystem and read in handle_mouse_input()
	#mouse_input = Vector2.ZERO
	#roll1D = 0.0
	#pitch1D = 0.0
	yaw1D = 0.0
	
	# added condition for mouse control toggle
	if event is InputEventMouseMotion && mouse_control_toggle && is_controllable:
		pass
		#var viewport_transform: Transform2D = get_tree().root.get_final_transform()
		# get relative mouse input
		#mouse_input += event.xformed_by(viewport_transform).relative * Vector2(mouse_sensitivity_x, mouse_sensitivity_y)
		
		# rotate the player on the 3D y-axis by mouse x-axis movement (i.e. left and right mouse movement rotates the player left and right)
		# we also need it inverted (hence the -)
		#mouse_input.x = clamp(mouse_input.x, -1.0, 1.0)
		#roll1D = -mouse_input.x
		# only rotate head up and down
		#mouse_input.y = clamp(mouse_input.y, -1.0, 1.0)
		#pitch1D = -mouse_input.y
		# clamp the head pitch so you can't look 360
		
		#print("mouse_input:" + str(mouse_input) + "\nX: " + str(roll1D) + "\nY: " + str(pitch1D))
		
	# Apart from Yaw, this is being superceded by the controller support from MouseControlSystem
	# I've tested it and apart from the visible reticle I think it feels the same
	# controller support too
	if (event != null && is_controllable):
		#if (Input.is_action_pressed("Pitch Up")):
		#	pitch1D = -Input.get_action_strength("Pitch Up")
		
		#if (Input.is_action_pressed("Pitch Down")):
		#	pitch1D = Input.get_action_strength("Pitch Down")
			
		if (Input.is_action_pressed("Yaw Left")):
			yaw1D = Input.get_action_strength("Yaw Left")
		
		if (Input.is_action_pressed("Yaw Right")):
			yaw1D = -Input.get_action_strength("Yaw Right")
			
		#if (Input.is_action_pressed("Roll Left")):
		#	roll1D = Input.get_action_strength("Roll Left")
		
		#if (Input.is_action_pressed("Roll Right")):
		#	roll1D = -Input.get_action_strength("Roll Right")

	elif (event != null):
		# if deactivated, use Translate Up to fire up engines
		if (Input.is_action_pressed("Translate Up") && !is_controllable):
			undock()
			power_up()
	#print("pitch: " + str(pitch1D))
	#print("yaw: " + str(yaw1D))
	#print("roll: " + str(roll1D))
		
#ship movement systems
func handle_movement():
	
	#current_speed = self.linear_velocity
	if (is_controllable):
		# rotation movement first
		# roll
		if (roll1D > 0.01 and roll1D <= 1.0 || roll1D < -0.01 and roll1D >= -1.0):
			var roll: Vector3 = get_global_transform().basis.z * -roll1D * roll_torque * rotation_dampener
			apply_torque_impulse(roll)
		# pitch
		if (pitch1D > 0.1 and pitch1D <= 1.0 || pitch1D < -0.1 and pitch1D >= -1.0):
			var pitch: Vector3 = get_global_transform().basis.x * pitch1D * pitch_torque  * rotation_dampener
			apply_torque_impulse(pitch)
		# yaw
		if (yaw1D > 0.1 and yaw1D <= 1.0 || yaw1D < -0.1 and yaw1D >= -1.0):
			apply_torque_impulse(get_global_transform().basis.y * yaw_torque * yaw1D * rotation_dampener) 
		# forward thrust
		# if we need to accelerate
	if (current_throttle >= 0):
		var current_thrust: float = forward_thrust * (current_throttle/max_throttle) * dampener
		# apply boost
		if (is_boosting):
			current_thrust *= boost_multiplier;
		apply_central_impulse(get_global_transform().basis.z * current_thrust);
		# if we need to reverse
	elif (current_throttle < 0):
		var current_thrust: float = -forward_thrust * (-current_throttle/max_throttle) * dampener
		# apply boost
		if (is_boosting):
			current_thrust *= boost_multiplier
		apply_central_impulse(get_global_transform().basis.z * current_thrust)
	else:
		glide_ship_z()
	
	# up and down
	if ((Input.is_action_pressed("Translate Up") ||  Input.is_action_pressed("Translate Down")) && is_controllable):
		if (Input.is_action_pressed("Translate Up")):
			var current_thrust = up_thrust * dampener
			apply_central_impulse(get_global_transform().basis.y * current_thrust)
			glide.y = -current_thrust
		if (Input.is_action_pressed("Translate Down")):
			var current_thrust = up_thrust * dampener
			apply_central_impulse(get_global_transform().basis.y * -current_thrust)
			glide.y = current_thrust
	# otherwise apply glide
	else:
		glide_ship_y()
		
		
	if ((Input.is_action_pressed("Strafe Left") ||  Input.is_action_pressed("Strafe Right")) && is_controllable):
		# left and right strafes
		if (Input.is_action_pressed("Strafe Left")):
			var current_thrust = strafe_thrust * dampener
			apply_central_impulse(get_global_transform().basis.x * current_thrust)
			glide.x = -current_thrust
		
		if (Input.is_action_pressed("Strafe Right")):
			var current_thrust = strafe_thrust * dampener
			apply_central_impulse(get_global_transform().basis.x * -current_thrust)
			glide.x = current_thrust
	else:
		glide_ship_x()




# Called when the node enters the scene tree for the first time.
func _ready():
	ship_model = find_ship_model()

	#var starbird: PackedScene = load("res://Objects/Ships/Orthani Fighter.tscn")
	#replace_ship_model_from_packed_scene(starbird)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
	handle_boosting(delta)
	handle_throttle(delta)
	handle_movement()
	# handle_mouse_control()
	handle_mouse_input()
	
func glide_ship_x():
		# otherwise glide
	if (glide.x != 0.0):
		#print("X glide:" + str(glide.x))
		apply_central_impulse(get_global_transform().basis.x * glide.x);
		glide.x *= thrustGlideReduction;
	
func glide_ship_y():
		# otherwise glide
	if (glide.y != 0.0):
		#print("Y glide:" + str(glide.y))
		apply_central_impulse(get_global_transform().basis.y * glide.y);
		glide.y *= thrustGlideReduction;
		
func glide_ship_z():
		# otherwise glide
	if (glide.z != 0.0):
		#print("Z glide:" + str(glide.z))
		apply_central_impulse(get_global_transform().basis.z * glide.z);
		glide.z *= thrustGlideReduction;
	
