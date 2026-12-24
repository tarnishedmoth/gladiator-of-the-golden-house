class_name EndlessLevel extends Level

func _ready() -> void:
	
	## Set up enemy director, etc TODO
	PlayerData.this
	PlayerData.this.current_level
	
	super()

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
		#PlayerData.this.current_loss_streak += 1 ## not needed?
		_record_playtime()
		
		## show UI
		#Juice.fade_in(retry_menu)
		await get_tree().process_frame
		#retry_menu.show() #launch retry menu ## CRITICAL TODO replace
		Main.halt("NOT IMPLEMENTED")
		
		assert(SaveLoad.current_save_slot == SaveLoad.ENDLESS_SAVE_SLOT) ## potential to harm other slots
		SaveLoad.delete_file(SaveLoad.get_filepath_for_slot(SaveLoad.current_save_slot))
