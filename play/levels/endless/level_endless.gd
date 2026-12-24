class_name EndlessLevel extends Level

const PLAYER_INSERT_PLACEHOLDER = preload("uid://c5wwjkucrew5h")

@export var actor_pool: Dictionary[PackedScene, int]

var ai: AIDirector

var _populated: bool = false

func _ready() -> void:
	
	# fix for bug
	use_randomized_rotation_and_mirror = false
	
	populate_level()
	super()

## Create a subtree of enemies tuned to difficulty
func populate_level() -> void:
	assert(not _populated)
	_populated = true
	p("Populating Endless level...")
	
	## Set up player placeholder
	var player: PlayerInsertPlaceholder = PLAYER_INSERT_PLACEHOLDER.instantiate()
	
	var interior_tiles: Array[Vector2i]
	for tile in base_tile_map_layer.get_used_cells():
		var valid_neighbors = base_tile_map_layer.get_surrounding_cells(tile).filter(
			func(n): return n in base_tile_map_layer.get_used_cells()
		)
		
		if valid_neighbors.size() == 6:
			interior_tiles.append(tile)
	
	p("%d interior tiles of %d all tiles." % [interior_tiles.size(), base_tile_map_layer.get_used_cells().size()])
	
	var player_starting_coord: Vector2i = interior_tiles.pick_random()
	assert(player_starting_coord != null)
	player.position = base_tile_map_layer.local_to_map(player_starting_coord)
	_directors_node.add_child(player)
	
	
	ai = AIDirector.new()
	
	var difficulty_factor: float = (maxf(
		PlayerData.this.current_level - PlayerData.this.current_loss_streak,
		PlayerData.this.current_level/2.0
		) + 1.0) * 40.0
	var score_remaining: float = difficulty_factor
	
	## Get all empty tiles
	var available_tiles: Array[Vector2i] = base_tile_map_layer.get_used_cells()
	available_tiles.erase(player_starting_coord)
	for adjacent_to_player in base_tile_map_layer.get_surrounding_cells(player_starting_coord):
		available_tiles.erase(adjacent_to_player)
	
	var actors_made: int = 0
	var loops_skipped: int = 0
	while score_remaining > 0.0:
		var ps: PackedScene = actor_pool.keys().pick_random()
		var actor_score: int = actor_pool[ps]
		
		if actor_score/score_remaining > 70.0:
			if loops_skipped > 20:
				## exit the loop with a score slightly below the difficulty threshold
				score_remaining -= actor_score
			## try again
			continue
		
		else:
			assert(ps.can_instantiate())
			var actor: Actor = ps.instantiate()
			
			var starting_coords: Vector2i = available_tiles.pick_random()
			available_tiles.erase(starting_coords)
			
			actor.position = base_tile_map_layer.map_to_local(starting_coords)
			ai.add_child(actor)
			
			score_remaining -= actor_score
			actors_made += 1
	
	p("Created %d actors." % actors_made)
	
	## Add the new subtree to the scene
	_directors_node.add_child(ai)
	_directors_node.move_child(ai, 0)


func check_objectives() -> void:
	if is_complete: return
	p("Checking game objectives...")
	await get_tree().process_frame
	if not _is_alive(): return  ## Bail if this Level was torn down during the awaited frame.

	if check_win_condition() == true:
		p("Player has won.")
		if play_win_sting:
			Main.play_battle_win()
		
		is_complete = true
		_record_playtime()
		
		## Save
		save_persistent_actors_data()
		Main.register_level_progressed()
		
		#hud.game_progress_timeline.update_value_from_player_data() ## TODO replace functionality?
		
		## show UI
		#Juice.fade_in(continue_menu)
		await get_tree().process_frame
		#continue_menu.show() ## CRITICAL TODO replace
		Main.halt("NOT IMPLEMENTED")


	elif check_lose_condition() == true:
		p("Player has lost.")
		if play_loss_sting:
			Main.play_battle_loss()
			
		is_complete = true
		PlayerData.this.current_loss_streak += 1 ## not needed?
		_record_playtime()
		
		## show UI
		#Juice.fade_in(retry_menu)
		await get_tree().process_frame
		#retry_menu.show() #launch retry menu ## CRITICAL TODO replace
		Main.halt("NOT IMPLEMENTED")
		
		assert(SaveLoad.current_save_slot == SaveLoad.ENDLESS_SAVE_SLOT) ## potential to harm other slots
		SaveLoad.delete_save()
