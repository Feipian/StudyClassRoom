extends Node

# Simple script to test syntax of NetworkController.gd
func _ready():
	print("Testing NetworkController.gd syntax...")
	# Try to load the script
	var script = load("res://core/NetworkController.gd")
	if script:
		print("✓ NetworkController.gd loaded successfully")
	else:
		print("❌ Failed to load NetworkController.gd")
	get_tree().quit()