extends EnemyBase
class_name Chicken

enum ChickenState {
	WALK,
	JUMP,
}

@export var jump_force: float = -250.0
@export var jump_lifetime: float = 3.0
@export var walk_duration: float = 3.0
@export var gravity_curve: Curve
var _state: ChickenState = ChickenState.WALK
var _in_air: float = 0.0
var gravity_multiplier: float = 1.0


func _ready() -> void:
	change_state(ChickenState.WALK)


func _apply_gravity(delta) -> void:
	if _state == ChickenState.JUMP and gravity_curve:
		var t: float = clampf(_in_air / jump_lifetime, 0.0, 1.0)
		gravity_multiplier = gravity_curve.sample(t)

	velocity.y += gravity * delta * gravity_multiplier


func update_behavior(delta) -> void:
	match _state:
		ChickenState.WALK:
			do_walk()
		ChickenState.JUMP:
			_in_air += delta
			if is_on_floor() and velocity.y >= 0:
				change_state(ChickenState.WALK)


func change_state(new_state: ChickenState) -> void:
	if _hit: return
	_state = new_state
	gravity_multiplier = 1.0
	match _state:
		ChickenState.WALK:
			animated_sprite_2d.play("walk")
			timer.start(walk_duration * randf_range(0.7, 1.3))
		ChickenState.JUMP:
			_in_air = 0.0
			velocity.y = jump_force
			animated_sprite_2d.play("jump")


func _on_timer_timeout() -> void:
	print("timeout")
	if _state == ChickenState.WALK:
		change_state(ChickenState.JUMP)
