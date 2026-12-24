extends MarginContainer

@export var continue_endless_button: Button
@export var display_summary: Label
@export var audio: AudioStreamPlayer

func _ready() -> void:
	assert(display_summary)
	
	visibility_changed.connect(_on_visibility_changed)
	

func populate() -> void:
	var save_path: String = SaveLoad.get_filepath_for_slot(SaveLoad.ENDLESS_SAVE_SLOT)
	var existing_save: SaveLoad.Metadata = SaveLoad.load_metadata_from_disk(save_path)
	
	var text: String
	if existing_save:
		text = existing_save.display_summary
		continue_endless_button.disabled = false
	else:
		text = "No existing run.\nStart a new one."
		continue_endless_button.disabled = true
	
	display_summary.text = text


func _on_visibility_changed() -> void:
	if visible:
		populate()
		if audio: audio.play()


func _on_new_endless_button_pressed() -> void:
	SaveLoad.current_save_slot = SaveLoad.ENDLESS_SAVE_SLOT
	## HACK TESTING
	PlayerData.new_playthrough(
		"ENDLESS", ## HACK
		PlayerData.STARTING_CLASSES.GREATSWORD,
		PlayerData.CHARACTER_SCENES.NOBODY
		)
	SaveLoad.save_game()
	Main.play_endless()

func _on_continue_endless_button_pressed() -> void:
	SaveLoad.load_game(SaveLoad.get_filepath_for_slot(SaveLoad.ENDLESS_SAVE_SLOT))
	var existing_run_data = PlayerData.this
	assert(existing_run_data.choice_name == "ENDLESS", "Not a valid save for Endless mode.") ## HACK
	Main.play_endless()
