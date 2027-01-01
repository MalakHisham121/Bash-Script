#!/usr/bin/bash
# we will make the sourcing in the top to load all things from there
# and can call them and use the things from it easily
source ./helpers.sh
source ./db_menu.sh
source ./sql_mode.sh
DB_ROOT="./databases"


function create_database(){
	local db_name="$1"
    if ! validate_identifier "$db_name"; then
    echo "Error: Invalid database name."
    return 1
    fi

	if [[ -d "$DB_ROOT/$db_name" ]]; then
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

	if [[ ${#dbs[@]} -eq 0 ]]; then 
		echo "NO DBs found yet ."
	else
		#echo "Existing databases:"
        for db in "${dbs[@]}"; do
            echo " - $db"
        done
    fi

}



function connect_database(){
	#here the logic will be that 
	local db_name="$1" #defne it as local to not making problems 
	#first we will read from the user the db name
	if ! validate_identifier "$db_name"; then
        echo "Invalid database name."
        return 1
    fi
	#read -rp "enter the db name to connect with it: " db_name
	#check if the db is existed it meaning we will connect it with the user and appearing the db_menu
	#otherwise we will tell him that the db name not existed and that meaning there is no connection happened
	if [[ ! -d "$DB_ROOT/$db_name" ]] ; then
    echo "this db name not existed please try again"
	return 1 #meaning non success 
    fi
	# #and passing the connected db name for the menu there cause we will need it there
	# connected_db_menu "$db_name"
}


function drop_database(){
	#here the logic will be that 
	local db_name="$1" #defne it as local to not making problems 
	#first we will read from the user the db name
	#if [[ -z "$db_name" ]]; then
	#	read -rp "enter the db name you want to delete it: " db_name
	#fi 
	#we need first to check if the name is entered valid or no
	#and then checking if there is folder with this valid name or no
	#now cause we are in droppng and deletng so we will need to make more
	if ! validate_identifier "$db_name"; then
    echo "Error: Invalid database name."
    return 1
    fi
	
	#check if the db is existed it meaning we will connect it with the user and appearing the db_menu
	#otherwise we will tell him that the db name not existed and that meaning there is no connection happened
	if [[ ! -d "$DB_ROOT/$db_name" ]] ; then
    echo "this db name not existed please try again"
	return 1 #meaning non success 
    fi


    # we will just need to make last user confirmation for deletion
# 	local confirm
# 	read -rp "Are you sure you want to delete this database? (y/n): " confirm
#     case "$confirm" in 
# 	y|Y)
# 		#otherwise that meaning the db name is existed so we will need to remove it sfolder

# #in bash if command in the check done successfully that meaning it will enter in then
# 	if rm -r "$DB_ROOT/$db_name" ; then 
#     echo "deleted done successfully"
# 	else
# 	echo "sorry there is a failure happened in dropping the db"

# 	fi
# 	;;

# 	n|N)
# 	echo "db deletion cancelled."
#             return 0   
# 			;;
#     *)
# 	echo "invalid choice "
# 	return 1
# 	;;


# 	esac

	#GUI EDIT
	#that the confirmation will happened there in the gui part
	if rm -r -- "$DB_ROOT/$db_name"; then
        echo "Database '$db_name' deleted successfully."
        return 0
    else
        echo "Failed to delete database '$db_name'."
        return 1
    fi


}


main_menu(){
PS3="Enter option from the main menu: "
select option in "Create Database" "List Database" "Connect Database" "Drop Database" "SQL Mode" "Exit"
do
case "${REPLY}" in
1)
	read -rp "Enter db name: " db_name
	create_database "$db_name"
	;;
2)
	list_databases
	;;
3)
     read -rp "Enter db name: " db_name

    if connect_database "$db_name"; then
        connected_db_menu "$db_name"
    fi
	;;
4)
	read -rp "Enter db name: " db_name
	read -rp "Delete '$db_name'? (y/n): " confirm
	[[ "$confirm" == [yY] ]] && drop_database "$db_name"
	;;
5)
	echo "You are moving to SQL made ^^..."
	sql_mode
	
	;;
6)
	exit
	;;
*)
	echo "Invalid option"
	;;

esac
done
}




#calling the function to can use it and test the menu

#we will stop calling it cause we will not calling it from inside the gui
#main_menu
