#!/usr/bin/bash

function sql_mode(){
local current_db=""
while true;
do
	prompt="sql [$current_db]> "
	if [[ -z "$current_db"  ]];then
	prompt="sql> "
	fi
	local query
	read -rp "$prompt" query;
	query=${query%;}
	case "${query,,}" in
	 "")
		 echo "Empty input"
		continue
		;;
	'exit')
		echo "You will get out of sql mode , bye :)"
		break
		;;
	'help')
		echo "How I could help you "
		#print list of supported commands 
		;;
	'show databases'|'list databases')
		list_databases
		;;
	'create database '*)
		local db_name=$(echo "$query" | awk '{print $3}')
		create_database "$db_name"
		;;
	'use '*)
		local db_name=$(echo "$query" | awk '{print $2}')
		if [[ ! -d "$DB_ROOT/$db_name" ]];then
		echo "Database not found"
		continue
		fi
		current_db="$db_name"
		;;
	'drop database '*)
		local db_name=$(echo "$query" | awk '{print $3}')
		if [[ ! -d "$DB_ROOT/$db_name" ]];then
		echo "Database not found"
		continue
		fi
		drop_database "$db_name"
		if [[ $db_name == $current_db ]]; then
		current_db=""
		fi
		;;
	*)
		echo "Sorry , unknown command"
		#print unkown command 
		;;
esac


done
}
