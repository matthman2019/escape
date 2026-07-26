@tool
class_name Player extends Minifigure

## Powerups interact with this signal.
signal obtainCollectible

#region variables
## Mini man's current acceleration.
var acceleration : Vector2 = Vector2.ZERO
## Mini man's velocity is multiplied by this every frame when friction is present.
var frictionConstant: float = 0.9
## Mini man's walk speed. This is how much he accelerates every frame.
var walkSpeed: float = 15
## Mini man's max walking speed. Speed is loosely clamped to this when walking.
var maxWalkSpeed: float = 75
## Maximum running speed. Speed is loosely clamped to this when running.
var maxRunSpeed: float = 1000
## Mini man's jump power. Put in a positive value; the jump() function makes it negative y.
var jumpPower: float = 1000
## Gravity's power.
var gravityPower: float = 50
## The max speed mini man can slide down a wall.
var wallholdMaxSpeed: float = 100

## Whether mini man is on the ground. Note that this can be true with coyote time.
var onGround: bool = true
## Time since last on the ground.
var timeSinceOnGround: float = 0
## Time since last holding a wall.
var timeSinceWallHold: float = 0
## If timeSinceOnGround exceeds this, lose the ability to jump (onGround becomes false)
var coyoteJumpTime: float = 0.3
## If timeSinceWallHold exceeds this, lose the ability to walljump (canWallJump becomes false)
var walljumpCoyoteTime: float = 0.2
## Whether mini man is currently walking.
var walking: bool = false
## The current walk direction, it's essentially the player's input but can be modified by other things.
## -1 is left, 0 is neither, 1 is right
var walkDirection: int = 0
## The last direction mini man walked in. Same values as walk direction, but no 0.
var lastWalkDirection: int = 1
## The last direction of a wall that mini man held on. Same values as walk direction, but no 0.
var lastWallHoldDirection: int = 1
## Whether miniman is skidding to stop right now.
var skidStopping: bool = false
## Whether mini man is running right now.
var running: bool = true
## Whether mini man was running when he jumped or not.
var runJumping: bool = false
## The speed threshold to start a running jump.
var runJumpSpeedThreshold: int = 200
## Whether mini man is wall holding right now. This is NOT affected by coyote time.
var wallHolding: bool = false
## Whether mini man can wall jump; this is affected by coyote time.
var canWallJump: bool = false
## Whether mini man can wall hold; this is usually set to false when jump attacking.
var canWallHold: bool = true
## Mini man's input freezes when he wall jumps, this is a helper variable for that.
## UPDATE: Mini man's jump doesn't freeze, but I'm not deleting this variable just yet.
var wallJumpFreeze: bool = false

## Whether mini man's watch is visible.
var watchEnabled: bool = true
## Whether mini man has his sword out and can attack.
var combatMode: bool = false
## The position where mini man should respawn.
@onready var respawnPosition: Vector2 = Vector2(position)

#endregion

#region rudimentary physics
# _ready is just binding to signals and loading.
# we also mark ourselves as the player in Globals.
func _ready() -> void:
	obtainCollectible.connect(_getCollectible)
	loadSave()
	Save.updateSaveVariables.connect(updateSave)
	Globals.player = self
	
	# god mode for when we're main scene
	if get_tree().current_scene == self:
		gravityPower = 0
		position = Vector2(960, 540)
	_unequipSword()

## applies acceleration to velocity.
func _apply_vectors(_delta: float):
	velocity += acceleration
	# move_and_slide does the rest

## Apply friction (passive or active)
func _friction(constant: float):
	# slowing down friction
	if onGround and not walking:
		velocity.x *= constant
		
	# actively stopping friction (works in air too)
	skidStopping = false
	if (walkDirection == 1 and velocity.x < 0) or (walkDirection == -1 and velocity.x > 0):
		velocity.x *= constant
		skidStopping = true
	
	# wallhold friction
	if wallHolding:
		velocity.y = clamp(velocity.y, -10000000, wallholdMaxSpeed)
	if wallJumpFreeze:
		velocity.x *= constant

## Resets acceleration to 0.
func _reset_acceleration():
	acceleration = Vector2.ZERO

## Applies gravity to acceleration.
func _gravity():
	acceleration += Vector2(0, gravityPower)

## Jump! Also handles onGround logic.
func jump():
	if onGround:
		velocity.y = -jumpPower
		onGround = false
		# running jump
		if running and abs(velocity.x) > runJumpSpeedThreshold:
			runJumping = true
			velocity.y -= abs(velocity.x) / 9
	
	elif canWallJump and velocity.y > 0:
		wallHolding = false
		canWallJump = false
		velocity.y = -jumpPower
		velocity.x = -3000 * lastWallHoldDirection
		_startWalljumpFreeze()

## Freezes inputs for a little bit after walljumping. Currently does nothing.
func _startWalljumpFreeze():
	# currently there's no need for this
	'''
	canWalk = false
	walking = false
	wallJumpFreeze = true
	walkDirection *= -1
	var tree = get_tree()
	#await tree.create_timer(0.1).timeout
	canWalk = true
	wallJumpFreeze = false
	'''
	return


## Reset onGround to true.
func _backOnGround():
	onGround = true
	runJumping = false
	timeSinceOnGround = 0
	

## clamps velocity to given value, both positive and negative.
func _clampVelocity(value: float, damp: float = 0.9):
	if velocity.x > value:
		velocity.x *= damp
	elif velocity.x < -value:
		velocity.x *= damp

## Process inputs on the x axis to walk.
func _processWalk(input_x: float):
	if abs(input_x) > 0.1:
		velocity.x += input_x
		walking = true
		if input_x > 0:
			walkDirection = 1
		else:
			walkDirection = -1
	else:
		walking = false
		walkDirection = 0

#endregion

#region attack
var attackHeld: float = 0
func _tallyAttackHoldTime(_delta: float):
	# deactivate any boost charge
	boostChargeLevel = 0
	auraColor = Color.BLACK
	boostHeld = 0
	if attacking:
		return
	if Input.is_action_just_pressed("boost"):
		_fireAttack()
func _fireAttack():
	attacking = true
	if onGround:
		await _activateComboSlash()
	else:
		await _activateJumpSlashAttack()
	attacking = false

var attacking: bool = false
@onready var weakSlashSound: AudioStream = preload("res://Assets/Audio/sfx/Sword/musicholder-sword-sound-260274.mp3")
@onready var strongSlashSound: AudioStream = preload("res://Assets/Audio/sfx/Sword/freesound_community-sword-slide-44167.mp3")
@onready var swordLungeSound: AudioStream = preload("res://Assets/Audio/sfx/Sword/roblox-sword-lunge-made-with-Voicemod.mp3")
@onready var slashAttackHitbox: PackedScene = preload("res://Scenes/Attacks/Player/Slash1.tscn")
@onready var jumpSlashAttackHitbox: PackedScene = preload("res://Scenes/Attacks/Player/JumpSlash.tscn")
@onready var spinSlashHitbox: PackedScene = preload("res://Scenes/Attacks/Player/SpinSlash.tscn")
## Activate attack
func _activateWeakAttack():
	Globals.sfx.playSoundEffect(weakSlashSound)
	animationTree.set("parameters/WalkingAttackTransition/transition_request", "quick slash 1")
	animationTree.set("parameters/WalkingAttackOneShot/request", true)
	var newSlash : Hitbox = slashAttackHitbox.instantiate()
	newSlash.setup(5, .25, true)
	add_child(newSlash)
	await newSlash.attackDone
'''func _activateStrongSlash():
	Globals.sfx.playSoundEffect(strongSlashSound)
	animationTree.set("parameters/WalkingAttackTransition/transition_request", "slash 1")
	animationTree.set("parameters/WalkingAttackOneShot/request", true)
	var newSlash : Hitbox = slashAttackHitbox.instantiate()
	newSlash.setup(10, .5, true)
	add_child(newSlash)
	await newSlash.attackDone'''
var currentSlashComboLevel: int = 0
func _activateComboSlash():
	# print(animationTree.get("parameters/SlashStateMachine/playback").get_current_node())
	if currentSlashComboLevel == 0:
		animationTree.get("parameters/SlashStateMachine/playback")
		animationTree.set("parameters/WalkingAttackTransition/transition_request", "slash 1")
		animationTree.set("parameters/WalkingAttackOneShot/request", true)
		animationTree.set("parameters/SlashStateMachine/conditions/endAtSlash1", false)
		animationTree.set("parameters/SlashStateMachine/conditions/endAtSlash2", false)
		animationTree.set("parameters/SlashStateMachine/conditions/startSlash2", false)
		animationTree.set("parameters/SlashStateMachine/conditions/startSlash3", false)
		var newSlash : Hitbox = slashAttackHitbox.instantiate()
		newSlash.setup(10, .5, true)
		add_child(newSlash)
		currentSlashComboLevel = 1
		Globals.sfx.playSoundEffect(weakSlashSound)
		#await newSlash.attackDone
	elif currentSlashComboLevel == 1:
		#animationTree.set("parameters/SlashStateMachine/conditions/endAtSlash1", false)
		animationTree.set("parameters/SlashStateMachine/conditions/startSlash2", true)
		currentSlashComboLevel = 2
		Globals.sfx.playSoundEffect(strongSlashSound)
	elif currentSlashComboLevel == 2:
		#animationTree.set("parameters/SlashStateMachine/conditions/endAtSlash2", false)
		animationTree.set("parameters/SlashStateMachine/conditions/startSlash3", true)
		currentSlashComboLevel = 3
		Globals.sfx.playSoundEffect(swordLungeSound)

# the following 3 functions are called by their respective animations
# to return the animationtree to normal
func _slash1Finished():
	if currentSlashComboLevel > 1:
		return
	animationTree.set("parameters/SlashStateMachine/conditions/endAtSlash1", true)
	currentSlashComboLevel = 0
func _slash2Finished():
	if currentSlashComboLevel > 2:
		return
	animationTree.set("parameters/SlashStateMachine/conditions/endAtSlash2", true)
	currentSlashComboLevel = 0
func _slash3Finished():
	currentSlashComboLevel = 0

## Activates the Jump Slash attack (or spin slash, if it's been unlocked)
func _activateJumpSlashAttack():
	animationTree.set("parameters/JumpSlashStateMachine/conditions/landJumpSlash", false)
	animationTree.set("parameters/FullAttackTransition/transition_request", "Jump Slash")
	animationTree.set("parameters/FullAttackOneShot/request", true)
	animationTree.set("parameters/WalkingAttackOneShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT)
	currentSlashComboLevel = 0
	# by the way, the logic for spin slash is inside the animation tree,
	# inside of the transitions of JumpSlashStateMachine. Check the expressions.
	
	# first, we go flying
	gravityPower *= 1.25
	canWallHold = false
	var newSpinSlash: Hitbox
	if obtainedSpinSlash: # make spin slash hitbox if necessary
		newSpinSlash = spinSlashHitbox.instantiate()
		newSpinSlash.setup(1, 100, true, true)
		add_child(newSpinSlash)
	while not onGround:
		await get_tree().process_frame
	
	# then land and hit!
	gravityPower /= 1.25
	canWallHold = true
	if newSpinSlash != null:
		newSpinSlash.queue_free()
	animationTree.set("parameters/JumpSlashStateMachine/conditions/landJumpSlash", true)
	Globals.sfx.playSoundEffect(swordLungeSound)
	var newSlash : Hitbox = jumpSlashAttackHitbox.instantiate()
	newSlash.setup(20, .5, true)
	add_child(newSlash)
	canMove = false
	await newSlash.attackDone
	canMove = true
	
#endregion

#region boost

@onready var UI : UILayer = $"../UI"
var boosting: bool = false
var boostAnimFreeze = false
var boostRecharge: float = 2.0
var hiJumpRecharge: float = 2.0
## how long one has to hold for boost to become hi jump
var highJumpTime: float = .5
var boostHeld: float = 0
var boostChargeLevel: int = 0

func _tallyBoostHoldTime(delta: float):
	# deactivate any attack charge
	attackHeld = 0
	if boosting:
		return
	if not Input.is_action_pressed("boost"):
		if boostHeld <= 0:
			return
		_applyBoost()
		boostHeld = 0
	else:
		boostHeld += delta
		if obtainedBoost:
			auraColor = Color.YELLOW
			boostChargeLevel = 1
			if boostHeld > highJumpTime and obtainedHiJump:
				auraColor = Color.GREEN
				boostChargeLevel = 2
		else:
			auraColor = Color.BLACK
			boostChargeLevel = 0
## Apply Boost (or Hi Jump)
func _applyBoost():
	if boosting:
		return
	boosting = true
	if boostChargeLevel == 1:
		if lastWalkDirection == 1:
			velocity.x += 3000 ## This is boost power
		elif lastWalkDirection == -1:
			velocity.x -= 3000
		_startBoostAnimFreeze()
		_playBoostSoundEffect()
		_startBoostReload(boostRecharge)
	elif boostChargeLevel == 2:
		velocity.y = -1700 ## This is hi jump power
		_startHiJumpAura()
		_playBoostSoundEffect()
		_startBoostReload(hiJumpRecharge)
	else:
		boosting = false
		return
func _startBoostReload(time: float):
	var tree = get_tree()
	boosting = true
	UI.showBoostReload(time)
	await tree.create_timer(time).timeout
	while not onGround:
		await tree.process_frame
	boosting = false
func _startBoostAnimFreeze():
	if boostAnimFreeze:
		return
	boostAnimFreeze = true
	auraColor = Color.YELLOW
	await get_tree().create_timer(0.3).timeout
	boostAnimFreeze = false
	auraColor = Color.BLACK
func _startHiJumpAura():
	auraColor = Color.GREEN
	await get_tree().create_timer(0.3).timeout
	auraColor = Color.BLACK
@onready var boostSounds = [
	preload("res://Assets/Audio/sfx/whoosh-sfx.wav"),
	preload("res://Assets/Audio/sfx/simple-whoosh.wav"),
]
func _playBoostSoundEffect():
	Globals.sfx.playSoundEffect(boostSounds.pick_random())
#endregion

#region save
func updateSave():
	Save.obtainedBoost = obtainedBoost
	Save.obtainedHiJump = obtainedHiJump
	Save.obtainedFireSuit = obtainedFireSuit
	Save.obtainedSpinSlash = obtainedSpinSlash
	Save.obtainedZip = obtainedZip
	Save.obtainedCrash = obtainedCrash
	Save.obtainedSmash = obtainedSmash
	Save.obtainedMagRail = obtainedMagRail
	Save.obtainedBoard = obtainedBoard
	Save.playerPosition = position
	Save.playerHealth = health
func loadSave():
	obtainedBoost = Save.obtainedBoost
	obtainedHiJump = Save.obtainedHiJump
	obtainedFireSuit = Save.obtainedFireSuit
	obtainedSpinSlash = Save.obtainedSpinSlash
	obtainedZip = Save.obtainedZip
	obtainedCrash = Save.obtainedCrash
	obtainedSmash = Save.obtainedSmash
	obtainedMagRail = Save.obtainedMagRail
	obtainedBoard = Save.obtainedBoard
	health = Save.playerHealth
	if Save.loadingCircumstance == Save.LoadingCircumstance.ROOMCHANGE:
		print("Player: Going to Entry Point")
		for entryPoint: EntryPoint in get_parent().find_children("*", "EntryPoint", true):
			if entryPoint.roomComingFrom == Save.currentRoom:
				position = entryPoint.position
				print("Found entry point and moved to it!")
				break
	elif Save.loadingCircumstance == Save.LoadingCircumstance.DEATH:
		health = maxHealth # get all health back
		position = respawnPosition
	else:
		position = Save.playerPosition
#endregion

#region collectibles
var obtainedBoost: bool = false
var obtainedHiJump: bool = false
var obtainedFireSuit: bool = false
var obtainedSpinSlash: bool = false
var obtainedZip: bool = false
var obtainedCrash: bool = false
var obtainedSmash: bool = false
var obtainedMagRail: bool = false
var obtainedBoard: bool = false

@onready var collectibleAquisition := $"../CollectibleAquisition"
func _getCollectible(collectibleName: Globals.Collectibles):
	var c = Globals.Collectibles
	match collectibleName:
		c.BOOST:
			obtainedBoost = true
		c.HIJUMP:
			obtainedHiJump = true
		c.FIRESUIT:
			obtainedFireSuit = true
		c.SPINSLASH:
			obtainedSpinSlash = true
		c.ZIP:
			obtainedZip = true
		c.CRASH:
			obtainedCrash = true
		c.SMASH:
			obtainedSmash = true
		c.MAGRAIL:
			obtainedMagRail = true
		c.BOARD:
			obtainedBoard = true
		_:
			pass
	collectibleAquisition.activate(Globals.CollectibleNameOnAquisition[collectibleName])
#endregion

## Sets the necessary variables when movement is disabled
func _handleDisabledMovement():
	_clampVelocity(maxWalkSpeed)
	running = false
	walking = false
	walkDirection = 0
	boostChargeLevel = 0

#region combat
@onready var sword: Sprite2D = $Skeleton2D/Hip/Torso/UpperTorso/LShoulder/LArm/LForearm/Sword
@onready var backSword: Sprite2D = $Skeleton2D/Hip/Torso/BackSword
@onready var LForearm: Bone2D = $Skeleton2D/Hip/Torso/UpperTorso/LShoulder/LArm/LForearm
@onready var torso: Bone2D = $Skeleton2D/Hip/Torso

func _equipSword():
	sword.visible = true
	backSword.visible = false
func _unequipSword():
	backSword.visible = true
	sword.visible = false

## Manages health
func _manageHealth(delta: float):
	_checkHealth()
	_doRegen(delta)
## If mini man hasn't been hurt in 10 seconds, start regeneration.
func _doRegen(delta: float):
	timeSinceHurt += delta
	if timeSinceHurt < 10:
		return
	health += (timeSinceHurt-10) * delta
## Checks if mini man has run out of health, and calls _die() if necessary.
func _checkHealth():
	if health <= 0:
		_die()
## Mini man dies.
func _die():
	RoomTransfer.roomReloadBecausePlayerDeath()
#endregion

## Process inputs into walking or jumping.
func _processInputs(delta: float):
	# watch switch
	if Input.is_action_just_pressed("watch switch"):
		watchEnabled = not watchEnabled
	
	## HEY! DON'T PUT NON-MOVING INPUTS UNDER THIS!!!
	if not canMove: # if we can't walk, return, but still clamp our velocity.
		_handleDisabledMovement()
		return
	
	var input_dir := Input.get_vector("left", "right", "up", "down") * walkSpeed
	_processWalk(input_dir.x)
	running = true# Input.is_action_pressed("run")
	if running:
		_clampVelocity(maxRunSpeed)
	else:
		_clampVelocity(maxWalkSpeed)
	if Input.is_action_pressed("jump") or input_dir.y < 0:
		jump()
	
	# boost (or sword attacks)
	if combatMode:
		_tallyAttackHoldTime(delta)
	else:
		_tallyBoostHoldTime(delta)
	
	# sword
	if Input.is_action_just_pressed("combat switch"):
		combatMode = not combatMode
		if combatMode:
			_equipSword()
		else:
			_unequipSword()

func _faceRight():
	scale = Vector2(1, 1)
	rotation_degrees = 0
func _faceLeft():
	scale = Vector2(1, -1)
	rotation_degrees = 180

@onready var animationPlayer := $AnimationPlayer
@onready var animationTree := $AnimationTree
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

## Updates mini man's UI
func _updateUI():
	UI.setHealthBar(health)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	queue_redraw()
	if Engine.is_editor_hint():
		return
	_processAnimations()
	_updateUI()
	_manageHealth(delta)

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
		

const HALFPI = PI/2
func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
		
	_reset_acceleration()
	_processInputs(delta)
	_friction(frictionConstant)
	_gravity()
	_apply_vectors(delta)
	#var stored_velocity: Vector2 = velocity
	move_and_slide()
	
	_setStartingPhysicsVariables(delta)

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
				
	'''if is_on_floor():
		_backOnGround()
	if is_on_wall():
		wallHolding = true
		timeSinceWallHold = 0'''

func _draw() -> void:
	var drawAura : bool = auraColor != Color.BLACK and not Engine.is_editor_hint()
	# recursively draw limbs
	var draw_lines_to_children = func(
		parentBone: Bone2D, 
		startingPos: Vector2, 
		startingRotation: float, 
		self_ref: Callable
		):
		for child in parentBone.get_children():
			if not child is Bone2D:
				continue
			assert(child is Bone2D)
			var nextRotation = parentBone.rotation + startingRotation
			var nextPos = startingPos + child.position.rotated(nextRotation)
			
			if drawAura:
				draw_line(startingPos, nextPos, auraColor, 20, true)
				draw_circle(nextPos, 10, auraColor)

			draw_line(startingPos, nextPos, Color.BLACK, 10, true)
			draw_circle(nextPos, 5, Color.BLACK)
			self_ref.call(child, nextPos, nextRotation, self_ref)
		# head
		if parentBone.name == "Neck":
			if drawAura:
				draw_circle(startingPos, 25, auraColor)
			#draw_circle(startingPos, 20, Color.BLACK, true, -1.0, true)
			draw_texture(headTexture, startingPos - headTextureOffset)
		# fists
		elif (parentBone.name == "LForearm" or parentBone.name == "RForearm") and fists:
			draw_circle(startingPos, 9, Color.BLACK, true, -1.0, true)
		elif watchEnabled and (parentBone.name == "LForearm"): # watch
			var watchColor = Color.BLUE
			if obtainedFireSuit:
				watchColor = Color.DARK_RED
			draw_circle(startingPos - Vector2(-5, 20).rotated(startingRotation + parentBone.rotation), 8, watchColor)
	var hip = $Skeleton2D/Hip
	draw_lines_to_children.call(hip, hip.position, 0, draw_lines_to_children)
	
	#draw_circle(Vector2.ZERO, 20.0, Color.BLACK)
	#draw_line(Vector2.ZERO, Vector2(0, 100), Color.BLACK, 10, true
