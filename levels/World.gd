extends Node

enum GameStates {PLAYING, ROUND_OVER, GAME_OVER}

var current_state: GameStates

func _ready():
	set_state(GameStates.PLAYING)

func _process(_delta):
	match current_state:
		GameStates.PLAYING:
			pass
		GameStates.ROUND_OVER:
			pass
		GameStates.GAME_OVER:
			pass

func set_state(new_state: GameStates) -> void:
	var prev_state = current_state
	current_state = new_state
	
	if prev_state == current_state: return
	
	match prev_state:
		GameStates.PLAYING:
			pass
		GameStates.ROUND_OVER:
			pass
		GameStates.GAME_OVER:
			pass
	
	match current_state:
		GameStates.PLAYING:
			pass
		GameStates.ROUND_OVER:
			print("WORLD STATE: ROUND OVER")
			get_tree().paused = true
			pass
		GameStates.GAME_OVER:
			pass



func _on_player_caught_by_keeper():
	set_state(GameStates.ROUND_OVER)
	pass # Replace with function body.
