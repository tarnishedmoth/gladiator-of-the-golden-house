extends Node2D

## used by the shadow enemies (mimics) in the return to colosseum level to correct a bug with art
@export var delete_shadow_sprite: bool = false

func _enter_tree() -> void:
	replace_art.call_deferred()

func replace_art() -> void:
	## Replace ourself and die
	var scene = PlayerData.this.get_character_scene()
	var instance = scene.instantiate()
	var actor_parent := get_parent() as Actor
	
	if "modulate" in instance:
		instance.modulate = modulate
	if "self_modulate" in instance:
		instance.self_modulate = self_modulate
	
	## Kind of a HACK. Fixes shadow sprites modulated by the mimic level
	if delete_shadow_sprite:
		if instance.has_node(^"Shadow"):
			instance.get_node(^"Shadow").free()
			print_debug("Removed shadow sprite")
		if instance.has_node(^"Generator/Shadow"):
			instance.get_node(^"Generator/Shadow").free()
			print_debug("Removed generator shadow sprite")
	
	replace_by(instance)
	
	if actor_parent:
		actor_parent.character_visual_root = instance
	
	queue_free()
