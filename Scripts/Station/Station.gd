extends Node3D
class_name Station

signal init_landing_pads(station)

@export var station_name:String
@export var station_description: String

@export var faction: String

enum State {
	Active, Closed, Damaged, Offline
}
@export var state: State

@export var missions: Array[Mission]
# GUI is hosted by the station
@onready var station_gui: StationGUI = $"Station GUI"

@export var market: Market

@export var shipyard: Shipyard

func _ready():
	station_gui.station = self
	# find the landing pads on the station
	for child in get_children():
			# particularly concerned with Hardpoints
			var pad := child as HangarLandingPad
			if pad is HangarLandingPad:
				print("Pad found!")
				#object_producing_signal.signal_name.connect(object_with_receiving_method.receiving_method_name)
				self.init_landing_pads.connect(pad._on_init)
	# connect the weapons to this WeaponsSystem
	init_landing_pads.emit(self)	
	
	
	
# when the player ship undocks, hide the client's station GUI
func undock():
	station_gui.hide()
