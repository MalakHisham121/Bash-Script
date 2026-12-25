#!/usr/bin/bash

DB_ROOT="./databases"
function create_database(){
	local db_name = "$1"
	if [[-z "$db_name" || !"$db_name" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]];
	then 
	echo "Error: Invalid database name."
	return	1
	fi

	if [[ -d "$DB_ROOT/$db_name" ]] then
		echo "Error: Database '$db_name' already exists."
		return 1
	fi

	mkdir -p "$DB_ROOT/$db_name"
	echo "Database '$db_name' created successfully."
}

function list_databases(){
	if [[ ! -d "$DB_ROOT" ]]; then 
		echo "No dbs founds."
		return 0
	fi
	local dbs=()
	for d in "$DB_ROOT"/*/; 
	do
		[[ -d "$d" ]] || continue
		dbs+=("$(basename "$d")")
	done

	if [[ ${#dbs[@]} -eq 0 ]] then 
		echo "NO DBs found yet ."
	else
		echo "Existing databases:"
        for db in "${dbs[@]}"; do
            echo " - $db"
        done
    fi

}

main_menu(){
while [true]
do
	select option in "Create Database" "List Database" "Connect Database" "Drop Database" "SQL Mode" "Exit"
read -rp "Choose option: "  x
case "${x}" in
1)
	read -rp "Enter db name: " db_name
	create_database "$db_name"
	;;
2)
	list_databases
	;;
3)
	;;
4)
	;;
5)
	;;
6)
	;;
*)
	echo "Invalid option"
	;;

esac
done
}
