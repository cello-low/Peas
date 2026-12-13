extends Node2D
@onready var level_label: Label = $HUD/LevelPanel/LevelLabel
@onready var fade: ColorRect = $HUD/Fade

var current_level_root: Node = null
var frame_input: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Set up the level
	fade.modulate.a = 1.0
	current_level_root = get_node("LevelRoot")
	await _load_level(Global.level, true)

# ------------------------------
# LEVEL MANAGMENT
# ------------------------------
func _load_level(level_number: int, first_load: bool) -> void:
	# Fade out
	if not first_load:
		await _fade(1.0)
	
	if current_level_root:
		current_level_root.queue_free()
		
	#change level
	var level_path = "res://scenes/Levels/level%s.tscn" % level_number
	current_level_root = load(level_path).instantiate()
	add_child(current_level_root)
	current_level_root.name = "LevelRoot"
	_setup_level(current_level_root)
	
	#fade in
	await _fade(0.0)
		
func _setup_level(level_root: Node) -> void:
	# update player icon
	var player = level_root.get_node_or_null("Player")
	if player:
		player.set_player_icon()
	
	# connect exit
	var exit = level_root.get_node_or_null("Exit")
	if exit:
		exit.body_entered.connect(_on_exit_body_entered)
	
	# connect enemies
	var enemies = level_root.get_node_or_null("Enemies")
	if enemies:
		for enemy in enemies.get_children():
			enemy.player_died.connect(_on_player_died)

# ------------------------------
# signal handlers
# ------------------------------
func _on_player_died(body):
	body.die()
	await _load_level(Global.level, false)

func _on_exit_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		Global.level += 1
		level_label.text = "Level: %s" % Global.level
		body.can_move = false
		await _load_level(Global.level, false)

# ------------------------------
# FADE
# ------------------------------
func _fade(to_alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(fade, "modulate:a", to_alpha, 1.5)
	await tween.finished
