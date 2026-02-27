#!/usr/bin/env -S godot --headless -s
extends SceneTree

func _ready():
	print("🧪 Testing backend connection...")
	
	# Test with Godot's HTTPRequest
	var http_request = HTTPRequest.new()
	root.add_child(http_request)
	
	var completed = false
	var success = false
	var http_code = -1
	
	http_request.request_completed.connect(func(result: int, http_code_param: int, headers: PackedStringArray, body: PackedByteArray):
		completed = true
		http_code = http_code_param
		success = (http_code >= 200 and http_code < 300)
		print("✅ Request completed!")
		print("   Result: %d" % result)
		print("   HTTP Code: %d" % http_code)
		print("   Body: %s" % body.get_string_from_utf8())
	)
	
	print("📡 Sending request to http://127.0.0.1:8080/health...")
	var error = http_request.request("http://127.0.0.1:8080/health", PackedStringArray(), HTTPClient.METHOD_GET)
	
	if error != OK:
		print("❌ Request failed with error: %d" % error)
		quit()
		return
	
	# Wait for response
	var timeout = 5.0
	var elapsed = 0.0
	
	while elapsed < timeout and not completed:
		await get_tree().create_timer(0.1).timeout
		elapsed += 0.1
		
	if not completed:
		print("❌ Timeout waiting for response after %.1f seconds" % elapsed)
	elif success:
		print("✅ Backend is responding!")
	else:
		print("❌ Backend returned error code: %d" % http_code)
	
	quit()
