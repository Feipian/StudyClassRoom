#!/bin/bash
# Cleanup old sessions from the database

# Connect to the database inside Docker container
docker exec learning-classroom-backend /bin/sh -c '
cd /app
# Remove all sessions (clean slate)
sqlite3 classroom.db "DELETE FROM sessions;"
echo "Deleted all sessions"

# Verify
sqlite3 classroom.db "SELECT COUNT(*) as session_count FROM sessions;"
'
