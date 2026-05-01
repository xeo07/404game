extends Node

signal changed
signal new_day(day_number: int)

@export var day_duration_seconds: float = 120.0
@export var start_hour: float = 8.0
@export var night_start_hour: float = 19.0
@export var night_end_hour: float = 6.0

var current_day: int = 1
var time_of_day: float = 8.0
var is_night: bool = false

func _ready():
	time_of_day = start_hour
	update_night_state()
	changed.emit()

func _process(delta):
	time_of_day += (24.0 / day_duration_seconds) * delta

	if time_of_day >= 24.0:
		time_of_day -= 24.0
		current_day += 1
		new_day.emit(current_day)

	update_night_state()
	changed.emit()

func update_night_state():
	is_night = time_of_day >= night_start_hour or time_of_day < night_end_hour

func get_time_text() -> String:
	var hour = int(time_of_day)
	var minute = int((time_of_day - hour) * 60.0)

	var hour_text = str(hour)
	var minute_text = str(minute)

	if hour < 10:
		hour_text = "0" + hour_text

	if minute < 10:
		minute_text = "0" + minute_text

	return hour_text + ":" + minute_text

func get_day_text() -> String:
	return "День " + str(current_day)

func get_light_color() -> Color:
	if is_night:
		return Color(0.35, 0.42, 0.65, 1.0)

	if time_of_day >= 6.0 and time_of_day < 8.0:
		return Color(0.8, 0.75, 0.65, 1.0)

	if time_of_day >= 17.0 and time_of_day < 19.0:
		return Color(0.9, 0.7, 0.55, 1.0)

	return Color(1.0, 1.0, 1.0, 1.0)
