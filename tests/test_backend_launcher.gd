extends Node

## BackendLauncher Test Script
## Run this to test if backend auto-launch is working

func test_backend_launcher() -> void:
	print("=" * 60)
	print("🧪 BackendLauncher Test")
	print("=" * 60)
	
	# Test 1: Check if BackendLauncher is loaded
	var launcher = get_node_or_null("/root/BackendLauncher")
	if launcher:
		print("✅ Test 1: BackendLauncher found in autoload")
	else:
		print("❌ Test 1: BackendLauncher NOT found in autoload")
		print("   Solution: Check project.godot [autoload] section")
		return
	
	# Test 2: Check backend ready status
	if launcher.is_backend_ready:
		print("✅ Test 2: Backend is ready")
	else:
		print("⏳ Test 2: Backend is NOT ready (launching...)")
	
	# Test 3: Wait for backend
	print("⏳ Test 3: Waiting for backend to be ready...")
	var success = await launcher.wait_for_backend()
	
	if success:
		print("✅ Test 3: Backend became ready successfully")
	else:
		print("❌ Test 3: Backend failed to become ready")
		return
	
	# Test 4: Check if can reach backend health endpoint
	print("🧪 Test 4: Testing backend health endpoint...")
	if await _test_health_endpoint():
		print("✅ Test 4: Backend health endpoint responds")
	else:
		print("❌ Test 4: Backend health endpoint not responding")
		return
	
	# Test 5: Check if CloudAuthSystem is available
	var auth = get_node_or_null("/root/CloudAuthSystem")
	if auth:
		print("✅ Test 5: CloudAuthSystem is available")
	else:
		print("⚠️  Test 5: CloudAuthSystem not found (will be created by LoginScreen)")
	
	print("=" * 60)
	print("✅ All tests passed! Backend auto-launch is working.")
	print("=" * 60)


func _test_health_endpoint() -> bool:
	var http_request = HTTPRequest.new()
	add_child(http_request)
	
	var error = http_request.request("http://localhost:8080/health")
	if error != OK:
		http_request.queue_free()
		return false
	
	# Wait for response
	var timeout = 3.0
	var elapsed = 0.0
	while elapsed < timeout:
		if http_request.is_request_completed():
			var response_code = http_request.get_response_code()
			http_request.queue_free()
			return response_code == 200
		
		await get_tree().create_timer(0.1).timeout
		elapsed += 0.1
	
	http_request.queue_free()
	return false


# Run this test
func _ready() -> void:
	await test_backend_launcher()
