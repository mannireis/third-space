extends CharacterBody2D

@onready var coyote_timer: Timer = $CoyoteTimer
@onready var jump_buffer_timer: Timer = $JumpBufferTimer

var coyote_time_activated: bool = false

const jump_height: float = -200.0
var gravity: float = 12.0
const max_gravity: float = 14.5

const max_speed: float = 80.0
const accelaration: float = 8.0
const friction: float = 10.0

func _physics_process(delta: float) -> void:
	var x_input := Input.get_axis("Left", "Right")
	var velocity_weight := delta * (accelaration if x_input else friction)
	velocity.x = lerp(velocity.x, x_input * max_speed, velocity_weight)
	
	if is_on_floor():
		coyote_time_activated = false
		gravity = lerp(gravity, 12.0, 12.0 * delta)
	else: 
		if coyote_timer.is_stopped() and !coyote_time_activated:
			coyote_timer.start()
			coyote_time_activated = true
		
		if Input.is_action_just_released("Jump") or is_on_ceiling():
			velocity.y *= 0.5
		
		gravity = lerp(gravity, max_gravity, 12.0 * delta)
	
	if Input.is_action_just_pressed("Jump"):
		if jump_buffer_timer.is_stopped():
			jump_buffer_timer.start()
	
	if !jump_buffer_timer.is_stopped() and (!coyote_timer.is_stopped() or is_on_floor()):
		velocity.y = jump_height
		jump_buffer_timer.stop()
		coyote_timer.stop()
		coyote_time_activated = true
	
	velocity.y += gravity
	
	move_and_slide()
