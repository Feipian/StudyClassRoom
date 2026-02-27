extends Node

## BackendLauncher - Docker-only mode
## Backend MUST be running via Docker: start-with-docker.bat

const BACKEND_URL = "http://127.0.0.1:8080/health"
const MAX_WAIT_TIME = 120.0  # 2 minutes for Docker to start
const CHECK_INTERVAL = 1.0   # Check every 1 second

# Signals
signal backend_ready
signal backend_failed(error: String)

# State
var is_backend_ready: bool = false
var is_initializing: bool = false

# Static tracking
static var _already_initialized: bool = false


func _ready() -> void:
	print("🚀 BackendLauncher initializing (Docker mode)...")
	
	# Prevent duplicate initialization
	if _already_initialized:
		print("⚠️  BackendLauncher already initialized globally, skipping duplicate...")
		backend_ready.emit()
		await get_tree().create_timer(0.1).timeout
		queue_free()
		return
	
	if is_initializing:
		print("⚠️  BackendLauncher already initializing, skipping...")
		return
	
	is_initializing = true
	_already_initialized = true
	
	print("✅ BackendLauncher: Waiting for Docker backend...")
	
	# Wait for Docker backend
	await _wait_for_docker_backend()
	
	is_initializing = false


## Wait for Docker backend to be ready
func _wait_for_docker_backend() -> void:
	print("📡 Checking Docker backend health...")
	
	# Quick check - is it already running?
	if await _is_backend_healthy():
		print("✅ Docker backend is already running!")
		is_backend_ready = true
		backend_ready.emit()
		return
	
	# Backend not ready yet, wait for Docker to start
	print("⏳ Docker backend not ready yet, waiting...")
	print("💡 Make sure you ran: start-with-docker.bat")
	print("💡 Verify with: docker ps (should show learning-classroom-backend)")
	
	var elapsed = 0.0
	var last_printed = 0.0
	var retry_count = 0
	
	while elapsed < MAX_WAIT_TIME:
		await get_tree().create_timer(CHECK_INTERVAL).timeout
		elapsed += CHECK_INTERVAL
		retry_count += 1
		
		if await _is_backend_healthy():
			print("✅ Docker backend is now ready!")
			is_backend_ready = true
			backend_ready.emit()
			return
		
		# Print progress every 10 seconds
		if elapsed - last_printed >= 10.0:
			print("   Still waiting... (%.0f/%.0f seconds) [attempts: %d]" % [elapsed, MAX_WAIT_TIME, retry_count])
			last_printed = elapsed
	
	# Timeout
	var error_msg = "Docker backend not responding after %.0f seconds" % MAX_WAIT_TIME
	print("❌ " + error_msg)
	print("💡 Troubleshooting:")
	print("   - Run: docker-compose logs")
	print("   - Check: docker ps")
	print("   - Restart: docker-compose restart")
	backend_failed.emit(error_msg)


## Check if backend is healthy using HTTP GET with signal callback
func _is_backend_healthy() -> bool:
	print("   [DEBUG] Testing backend health with HTTP request")
	
	var http_request = HTTPRequest.new()
	add_child(http_request)
	
	# Create a flag to track the response
	var response_data = {"received": false, "code": -1}
	
	# Connect the signal BEFORE making the request
	var callback = func(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray):
		print("   [DEBUG] HTTP callback fired! Result: %d, Code: %d" % [result, response_code])
		response_data["received"] = true
		response_data["code"] = response_code
	
	http_request.request_completed.connect(callback)
	
	# Make the request
	var error = http_request.request(BACKEND_URL)
	print("   [DEBUG] HTTP request sent, error: %d" % error)
	
	if error != OK:
		http_request.queue_free()
		return false
	
	# Wait for callback to fire
	var elapsed = 0.0
	while elapsed < 3.0:
		if response_data["received"]:
			http_request.queue_free()
			if response_data["code"] == 200:
				print("   [DEBUG] ✓ Backend responded with HTTP 200!")
				return true
			else:
				print("   [DEBUG] ✗ Backend responded with code %d" % response_data["code"])
				return false
		
		await get_tree().create_timer(0.05).timeout
		elapsed += 0.05
	
	print("   [DEBUG] ✗ No callback after 3 seconds")
	http_request.queue_free()
	return false


## Public method: Wait for backend to be ready
## Call this from LoginScreen to check if backend is running
func wait_for_backend() -> bool:
	print("⏳ Checking if backend is ready...")
	
	# Try a quick health check first
	if await _is_backend_healthy():
		print("✅ Backend is running!")
		is_backend_ready = true
		return true
	
	print("📡 Backend not ready yet, waiting...")
	
	# If not ready, wait for it with retries
	var timeout = 120.0
	var elapsed = 0.0
	var last_printed = 0.0
	
	while elapsed < timeout:
		await get_tree().create_timer(1.0).timeout
		elapsed += 1.0
		
		# Check health
		if await _is_backend_healthy():
			print("✅ Backend is now ready!")
			is_backend_ready = true
			return true
		
		# Print progress every 10 seconds
		if elapsed - last_printed >= 10.0:
			print("   Still waiting... (%.0f/%.0f seconds)" % [elapsed, timeout])
			last_printed = elapsed
	
	print("❌ Backend is not responding after %.0f seconds" % timeout)
	print("   Try: docker-compose logs")
	return false
