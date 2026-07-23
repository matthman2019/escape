@tool
class_name CutscenePlayer
extends Player

## This is the player's inputs.
var inputVector: Vector2 = Vector2.ZERO
var isRunning: bool = true

var doPhysics: bool = true

#region rudimentary physics
# _ready is just binding to signals and loading.
# we also mark ourselves as the player in Globals.
func _ready() -> void:
	Globals.player = self
	
	# god mode for when we're main scene
	if get_tree().current_scene == self:
		gravityPower = 0
		position = Vector2(960, 540)
	_unequipSword()


## Sets the necessary variables when movement is disabled
func _handleDisabledMovement():
	_clampVelocity(maxWalkSpeed)
	running = false
	walking = false
	walkDirection = 0
	boostChargeLevel = 0



## Process inputs into walking or jumping.
## Since this is a cutscene player, this is controlled by variables and not inputs.
## Boosting and attacking (by inputs) are disabled in cutscenes.
func _processInputs(_delta: float):
	## HEY! DON'T PUT NON-MOVING INPUTS UNDER THIS!!!
	if not canMove: # if we can't walk, return, but still clamp our velocity.
		_handleDisabledMovement()
		return
	
	var input_dir := inputVector * walkSpeed
	_processWalk(input_dir.x)
	running = isRunning
	if running:
		_clampVelocity(maxRunSpeed)
	else:
		_clampVelocity(maxWalkSpeed)
	if input_dir.y < 0:
		jump()
	
	

func _processAnimations():
	# maybe use an animation tree eventually
	var speed = 1
	var anim = "idle"
	# animationPlayer.play("slash 2")
	
	# first, scale (direction)
	# operations if walking
	if walkDirection == 1:
		_faceRight()
		lastWalkDirection = 1
	elif walkDirection == -1:
		_faceLeft()
		lastWalkDirection = -1
	
	# animation handling
	if not onGround:
		if wallHolding:
			anim = "walljump hold"
			if lastWalkDirection == 1:
				_faceLeft()
			else:
				_faceRight()
				
		elif runJumping:
			anim = "running jump"
		elif velocity.y < 0:
			anim = "jump up"
		else:
			anim = "fall down"
	elif abs(velocity.x) > 46:
		if skidStopping and running:
			anim = "skid"
		elif running:
			anim = "run"
			if boostAnimFreeze:
				speed = 0
			else:
				speed = clamp(abs(velocity.x) / 500, 1, 20)
		elif walking:
			anim = "walk"
		else:
			anim = "idle"
	else:
		anim = "idle"
	#animationPlayer.play(anim)
	#animationPlayer.speed_scale = speed
	animationTree.set("parameters/MovementTransition/transition_request", anim)
	animationTree.set("parameters/MovementSpeedScale/scale", speed)


# thanks gemini!
func _isValueInRange(value: float, center: float, margin: float) -> bool:
	var min_val = center - margin
	var max_val = center + margin
	return value >= min_val and value <= max_val

func _setStartingPhysicsVariables(delta: float):
	wallHolding = false # there's a separate variable for coyote wall jumping
	timeSinceOnGround += delta
	timeSinceWallHold += delta
	if timeSinceOnGround > coyoteJumpTime: # coyote jump
		onGround = false
	if timeSinceWallHold > walljumpCoyoteTime:
		canWallJump = false
		

## This player is a cutscene player. It cannot take inputs.
## This changes this function slightly.
func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
		
	_reset_acceleration()
	_processInputs(delta)
	
	if doPhysics:
		_friction(frictionConstant)
		_gravity()
		_apply_vectors(delta)
		_setStartingPhysicsVariables(delta)
	else:
		onGround = true
	move_and_slide()
	
	
	
	for i in get_slide_collision_count():
		var collision : KinematicCollision2D = get_slide_collision(i)
		# var collider = collision.get_collider()
		
		# if we're standing on ground and the angle is one we can stand on, go back on ground
		var tileRID = collision.get_collider_rid()
		var layer = PhysicsServer2D.body_get_collision_layer(tileRID)
		var normalAngle = collision.get_normal().angle() * -1
		if layer == 1:
			if _isValueInRange(normalAngle, HALFPI, floor_max_angle):
				_backOnGround() # go back on ground
			if not canWallHold:
				continue
			if is_equal_approx(normalAngle, 0.0) and not walkDirection == 1:
				wallHolding = true
				canWallJump = true
				timeSinceWallHold = 0
				walkDirection = -1
				lastWallHoldDirection = -1
			elif is_equal_approx(normalAngle, -PI) and not walkDirection == -1:
				wallHolding = true
				canWallJump = true
				timeSinceWallHold = 0
				walkDirection = 1
				lastWallHoldDirection = 1
				
