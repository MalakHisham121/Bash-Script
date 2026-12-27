#!/bin/bash


#this file will appear the menu of the main functions that the user can make on the connected db so we will need
#to know the connected db name



connected_db_menu(){

local db_name="$1"
echo "welcome in your connected db $db_name"
echo "please select an option"
local PS3="Connected DB ($db_name) - Enter option: "
select option in "Create Table" "List Tables" "Drop Table" "Insert into Table" "Select From Table" "Delete From Table" "Update Row" "Retuen back to main menu"
do
case "${REPLY}" in
1)
	
	;;
2)
	
	;;
3)
	;;
4)
	;;
5)
	;;
6)

    ;;
7)

;;
8)
#here we will need to return the user back to the main menu
	#exit(0) # we will use return here not exit causr it is a function in the end and the exit will terminate the whole 
	 echo "Returning to main menu..."
     return 0
	;;
*)
	echo "Invalid option"
	;;

esac
done
}
