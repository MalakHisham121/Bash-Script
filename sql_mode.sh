#!/usr/bin/bash

function active_db_check(){
          local current_db="$1"

	  if [[ -z "$current_db" ]];then
		echo "No database selected. Run USE <db_name>" 
		return 1
	  fi

}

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
	'show tables'|'list tables')
		active_db_check "$current_db" || continue
		list_tables "$DB_ROOT/$current_db"
		;;
	'create database '*)
		local db_name=$(echo "$query" | awk '{print $3}')
		create_database "$db_name"
		;;
	'create table '*)
		active_db_check "$current_db" || continue
		local table_name=$(echo "$query" | awk '{print $3}')
		table_name="${table_name%%(*}"
		
		local columns=`echo "$query" | sed -n 's/.*(\(.*\)).*/\1/p'`

		IFS=',' read -ra cols <<< "$columns"

		local col_defs=()
		for col in "${cols[@]}";do
		read -r col_name col_type <<< "$col"
		col_defs+=("$col_name:$col_type")
		done
		create_table_core "$DB_ROOT/$current_db" "$table_name" "${col_defs[@]}"
		;;
	'insert into '*)
		active_db_check "$current_db" || continue
		local table_name=$(echo "$query" | awk '{print $3}')
		table_name="${table_name%%(*}"
		
		local vals=`echo "$query" | sed -n 's/.*(\(.*\)).*/\1/p'`

		IFS=',' read -ra raw_vals <<< "$vals"
		
		local clean_vals=()
		for val in "${raw_vals[@]}";do
			val=$(echo "$val" | xargs)
			clean_vals+=("$val")
		done

		insert_row_core "$DB_ROOT/$current_db" "$table_name" "${clean_vals[@]}"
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
	'drop table '*)
		active_db_check "$current_db" || continue
		local table_name=$(echo "$query" | awk '{print $3}')
		drop_table "$DB_ROOT/$current_db" "$table_name"
		;;
	'delete from '*)
		active_db_check "$current_db" || continue	
		local table_name=$(echo "$query" | awk '{print $3}')
		if [[ ${query,,} != *" where "* ]];then
			echo "Error: WHERE clause required (e.g. DELETE FROM users WHERE id = 1)"
			continue
		fi

		id=${query##*=}
		id=$(echo "$id" | xargs)
		delete_row_from_table "$DB_ROOT/$current_db" "$table_name" "$id"	

		;;
	'select * from '*)
		active_db_check "$current_db" || continue	
		local table_name=$(echo "$query" | awk '{print $4}')
		local id="*"

		if [[ ${query,,} == *" where "* ]];then
			id=${query##*=}
			id=$(echo "$id" | xargs)
		fi

		select_from_table "$DB_ROOT/$current_db" "$table_name" "$id"
		;;
	*)
		echo "Sorry , unknown command"
		#print unkown command 
		;;
esac


done
}
