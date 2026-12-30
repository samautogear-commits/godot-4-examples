extends AnimatableBody3D
# A platform that moves from stop to stop and carries whoever stands on it.
# With Needs Player on, it is a lift: it goes when the player steps on, and comes back when they are gone.
# Node tree: Platform (this script) > the model, CollisionShape3D, Top (Area3D, only for the lift)

signal arrived(stop: int)

@export var stops: Array[Vector3] = [Vector3.ZERO, Vector3(0, 3, 0)]  # seen from where the platform stands
@export var speed := 2.0  # meters in a second
@export var wait := 1.5  # seconds at every stop
@export var needs_player := false

var home: Vector3
var stop := 0  # the stop where it is, or where it is going
var from: Vector3
var to: Vector3
var seconds := 0.0  # how long this trip takes. 0 means that it stands still
var time := 0.0
var pause := 0.0
var rider: Node3D
var ride_done := false


func _ready() -> void:
	home = global_position
	from = home + stops[0]
	to = from
	pause = wait
	if needs_player:
		$Top.body_entered.connect(_on_top_entered)
		$Top.body_exited.connect(_on_top_exited)


func _physics_process(delta: float) -> void:
	if seconds > 0.0:
		time = minf(time + delta, seconds)
		# smoothstep starts slowly and stops slowly
		global_position = from.lerp(to, smoothstep(0.0, 1.0, time / seconds))
		if time == seconds:
			seconds = 0.0
			pause = wait
			ride_done = true
			arrived.emit(stop)
	elif pause > 0.0:
		pause -= delta
	elif not needs_player:
		go_to((stop + 1) % stops.size())
	elif rider and not ride_done:
		go_to((stop + 1) % stops.size())
	elif not rider and stop != 0:
		go_to(0)


func go_to(number: int) -> void:
	from = to
	to = home + stops[number]
	stop = number
	time = 0.0
	seconds = from.distance_to(to) / speed


func _on_top_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		rider = body
		ride_done = false
		if seconds == 0.0:
			pause = 0.4  # a short moment before it starts


func _on_top_exited(body: Node3D) -> void:
	if body == rider:
		rider = null
		pause = wait
