extends CharacterBody2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var jump_sound: AudioStreamPlayer2D = $jumpSound
@onready var death_sound: AudioStreamPlayer2D = $deathSound
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

@export var player_skin_1: SpriteFrames
@export var player_skin_2: SpriteFrames
@export var player_skin_3: SpriteFrames

const SPEED = 300.0
const JUMP_VELOCITY = -780.0
var alive = true
var can_move = true
var frame_index: int = 0

func _ready() -> void:
	set_player_icon()

#changes frame/appearance depending on the level
func set_player_icon() -> void:
	if Global.level == 4 or Global.level == 5:
		animated_sprite_2d.sprite_frames = player_skin_2
	elif Global.level == 6 or Global.level == 7:
		animated_sprite_2d.sprite_frames = player_skin_3
	else:
		animated_sprite_2d.sprite_frames = player_skin_1
#---------------
#MECHANICS CODE
#---------------
func _physics_process(delta: float) -> void:
	if !alive:
		velocity = get_gravity() * 0.1
	# add animation
	if velocity.x > 1 or velocity.x < -1:
		animated_sprite_2d.animation = "running"
	else:
		animated_sprite_2d.animation = "idle"
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		animated_sprite_2d.animation = "jumping"
	if can_move:
		# Handle jump.
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY
			jump_sound.play()

		# Get the input direction and handle the movement/deceleration.
		var direction := Input.get_axis("left", "right")
		if direction:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)

		move_and_slide()
		
		if direction == 1.0:
			animated_sprite_2d.flip_h = false
		elif direction == -1.0:
			animated_sprite_2d.flip_h = true
			
func die() -> void:
	death_sound.play()
	animated_sprite_2d.animation = "dying"
	alive = false
	collision_shape_2d.set_deferred("disabled", true)
	#make sure you renable this after restart
