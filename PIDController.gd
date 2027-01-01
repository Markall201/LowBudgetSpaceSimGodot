# Based on https://vazgriz.com/621/pid-controllers/

extends Node
class_name PIDController

@export var proportionalGain:float
@export var integralGain:float
@export var derivativeGain:float

@export var integralSaturation:float

# the value range of the output result
# e.g. if this output is to be used instead of a controller input, use -1 and 1
@export var outputMin:float = -1.0
@export var outputMax:float = 1.0

#var errorLast:float = 0.0
var valueLast:float = 0.0

var integrationStored:float = 0.0

func update(delta:float, currentValue:float, targetValue:float):
	var error:float = targetValue - currentValue;
	var P:float = proportionalGain * error;
	
	#var errorRateOfChange:float = (error - errorLast) / delta;
	#errorLast = error;
	
	var valueRateOfChange:float = (currentValue - valueLast) / delta;
	valueLast = currentValue;
	
	var D:float = derivativeGain * -valueRateOfChange;
	
	
	integrationStored = integrationStored + (error * delta);
	integrationStored = clamp(integrationStored, -integralSaturation, integralSaturation);
	var I:float = integralGain * integrationStored;
	
	var result:float = clamp(P + I + D, outputMin, outputMax);
	
	return result;
	
func angleDifference(a:float, b:float):
	#calculate modular difference, and remap to [-180, 180]
	return fmod(a - b + 540.0, 360.0) - 180.0;  
	
	
	
func updateAngle(delta:float, currentAngle:float, targetAngle:float):
	var error:float = angleDifference(targetAngle, currentAngle);
	var P:float = proportionalGain * error;
	
	#var errorRateOfChange:float = angleDifference(error, errorLast) / delta;
	#errorLast = error;
	
	var valueRateOfChange:float = angleDifference(currentAngle, valueLast) / delta;
	valueLast = currentAngle;
	
	var D:float = derivativeGain * -valueRateOfChange;
	
	
	integrationStored = integrationStored + (error * delta);
	integrationStored = clamp(integrationStored, -integralSaturation, integralSaturation);
	var I:float = integralGain * integrationStored;
	
	var result:float = clamp(P + I + D, outputMin, outputMax);
	
	return result;
