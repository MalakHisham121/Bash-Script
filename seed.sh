#!/usr/bin/bash

SCRIPT_DIR="$(dirname "${BASH_SOURCE[0]}")"
DB_ROOT="$SCRIPT_DIR/databases"

mkdir -p "$DB_ROOT/test_db"

cat << 'EOF' > "$DB_ROOT/test_db/.users.meta"
table_name:users
columns:3
id:int
name:string
age:int
EOF

cat << 'EOF' > "$DB_ROOT/test_db/users.data"
1:Ali:22
2:Sara:25
3:Omar:21
EOF

echo "Seed complete: created test_db with users table."
