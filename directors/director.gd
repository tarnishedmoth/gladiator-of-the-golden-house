class_name Director extends Node2D

## Has control of game actor(s). This could be the player, or enemy AI.
## If this were multiplayer, this is like different players. All characters on
## the game board on the same team should be controlled by one director.
##
## We will likely only ever have two Directors in a game at once, the player and
## the AI enemy director. But this architecture does open the possibility for
## shared screen multiplayer or maybe multiple AI directors, allies or enemies.

signal turn_taken(Director)

const VERBOSE:bool = false
const DIRECTOR_CHANGE_TIMEOUT: float = 0.4

var actors: Array[Actor] ## Order of items in array is important.

var is_active: bool = false
var turn_count: int = 0 ## not the same as Level.turn_count. This is the number of the current turn (increments at start of turn).

func p(args):
	print_rich("[bgcolor=black][color=white]", "Director %s : " % name, args)

##
## CRITICAL
##
## Do not override in extending classes.
##
## Fire this when giving control/agency to this director to take their turn.
## Called by [Level].
func take_turn() -> void:
	## Do turn stuff
	is_active = true
	turn_count += 1
	if VERBOSE: p("It's my turn!..")
	await get_tree().create_timer(DIRECTOR_CHANGE_TIMEOUT).timeout ## waiting
	
	## Check actors
	if not actors.is_empty():
		actors = actors.filter(func(actor): return is_instance_valid(actor)) ## null check
	
	if actors.is_empty():
		if VERBOSE: p("No actors to take turn with.")
		end_turn()
		return
	
	for actor in actors:
		if actor.is_active:
			actor.on_turn_start()
	
	_on_turn_started()
	
## Not intended to interrupt, but to indicate we are finished.
## Call this in your extending class to end the turn.
func end_turn() -> void:
	for actor in actors:
		if actor.is_active:
			actor.on_turn_end()
	
	## Indicate we're done
	is_active = false
	if VERBOSE: p("Ending turn...")
	turn_taken.emit(self)

##
## CRITICAL
##
## Override me in extending classes. And do turn stuff.
func _on_turn_started():
	if VERBOSE: print_debug("Method not overriden--check extending class script.")
	pass


func clear_and_repopulate_actors_from_children() -> void:
	actors.clear()
	for child in get_children():
		if child is Actor:
			actors.push_back(child)
	
	if VERBOSE: p("Found %d actors." % actors.size())


func actors_have_remaining_energy() -> bool:
	for actor in actors:
		if actor.is_active:
			if actor.energy > 0:
				return true
	return false
	
## Given an array of [Action]s, finds if any can be used by any [Actor] in [member actors].
func actors_have_usable_actions(actions: Array[Action]) -> bool:
	for actor in actors:
		if actor.is_active:
			for action in actions:
				if action.can_player_enter(actor, true):
					return true
	return false

func has_actors() -> bool:
	return false if actors.is_empty() else true
