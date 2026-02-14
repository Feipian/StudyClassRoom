extends Node

# Test script to verify scene transitions work
# Run this with: godot --script test_scene_transition.gd

func _ready():
	print("Testing scene transition...")
	
	# Test that the scene file exists
	var scene_path = "res://StudyScene/StudyScene.tscn"
	if ResourceLoader.exists(scene_path):
		print("✓ StudyScene.tscn exists at:", scene_path)
		
		# Test that it can be loaded
		var scene_resource = load(scene_path)
		if scene_resource:
			print("✓ StudyScene.tscn can be loaded successfully")
			
			# Test that it can be instantiated
			var scene_instance = scene_resource.instantiate()
			if scene_instance:
				print("✓ StudyScene.tscn can be instantiated successfully")
				scene_instance.queue_free()
			else:
				print("❌ Failed to instantiate StudyScene.tscn")
		else:
			print("❌ Failed to load StudyScene.tscn")
	else:
		print("❌ StudyScene.tscn does not exist at:", scene_path)
	
	print("Test completed")
	get_tree().quit()