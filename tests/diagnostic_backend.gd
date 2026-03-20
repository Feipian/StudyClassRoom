extends Node

## Diagnostic script to test backend launching

func test_backend_path() -> void:
	print("=" * 60)
	print("🔍 BACKEND LAUNCHER DIAGNOSTICS")
	print("=" * 60)
	
	var backend_exe = "learningClassRoomBackend-Go/classroom-server.exe"
	var absolute_path = ProjectSettings.globalize_path(backend_exe)
	
	print("\n1️⃣ File Check:")
	print("   Relative path: ", backend_exe)
	print("   Absolute path: ", absolute_path)
	
	# Check if file exists
	var file = FileAccess.open(absolute_path, FileAccess.READ)
	if file != null:
		print("   ✅ Executable EXISTS")
		file.close()
	else:
		print("   ❌ Executable NOT FOUND")
		return
	
	print("\n2️⃣ Backend Directory Check:")
	var backend_dir = ProjectSettings.globalize_path("learningClassRoomBackend-Go/")
	print("   Directory: ", backend_dir)
	
	# Check for .env file
	var env_file = FileAccess.open(backend_dir + ".env", FileAccess.READ)
	if env_file != null:
		print("   ✅ .env file EXISTS")
		env_file.close()
	else:
		print("   ⚠️  .env file NOT FOUND (might cause JWT_SECRET issue)")
	
	# Check for classroom.db
	var db_file = FileAccess.open(backend_dir + "classroom.db", FileAccess.READ)
	if db_file != null:
		print("   ✅ Database file EXISTS")
		db_file.close()
	else:
		print("   ⚠️  Database file NOT FOUND (will be created)")
	
	print("\n3️⃣ Environment Variables:")
	var jwt_secret = OS.get_environment("JWT_SECRET")
	if jwt_secret.is_empty():
		print("   ❌ JWT_SECRET: NOT SET")
	else:
		var jwt_len = len(jwt_secret)
		print("   ✅ JWT_SECRET: SET (length=", jwt_len, ")")
	
	print("\n4️⃣ Manual Backend Test:")
	print("   Attempting to start backend...")
	
	var pid = OS.create_process(absolute_path, PackedStringArray())
	if pid > 0:
		print("   ✅ Process started with PID: ", pid)
		print("   ⏳ Waiting 3 seconds for backend to start...")
		await get_tree().create_timer(3.0).timeout
		
		print("\n5️⃣ Health Check Test:")
		var healthy = await _test_health()
		if healthy:
			print("   ✅ Backend is responding!")
		else:
			print("   ❌ Backend is NOT responding")
			print("   💡 Check backend console for errors")
		
		# Kill the process
		OS.kill(pid)
		print("\n   Process killed (PID: ", pid, ")")
	else:
		print("   ❌ Failed to start process")
	
	print("\n" + "=" * 60)

func _test_health() -> bool:
	var http_request = HTTPRequest.new()
	add_child(http_request)
	
	var request_completed = false
	var response_code = 0
	
	http_request.request_completed.connect(func(result: int, http_code: int, headers: PackedStringArray, body: PackedByteArray):
		request_completed = true
		response_code = http_code
	)
	
	var error = http_request.request("http://localhost:8080/health")
	if error != OK:
		print("   Request error: ", error)
		http_request.queue_free()
		return false
	
	var timeout = 3.0
	var elapsed = 0.0
	while elapsed < timeout:
		if request_completed:
			http_request.queue_free()
			return response_code == 200
		
		await get_tree().create_timer(0.1).timeout
		elapsed += 0.1
	
	print("   Health check timeout")
	http_request.queue_free()
	return false

func _ready():
	await test_backend_path()
