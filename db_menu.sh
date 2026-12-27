#!/bin/bash


#this file will appear the menu of the main functions that the user can make on the connected db so we will need
#to know the connected db name





create_table(){
# و كما قال الفنان 
# انتي اي كلام انتي اي كلام انتي اي كلاااااام اه انتي اي كلام

#now here we already having the connected db name so we will 
#to access this db folder and making 2 files inside it

#here we already cause of sourcing we can acccess the db root directly 
local target_folder="$1"
local table_name
read -rp "what the table name? " table_name

#first we check if the table name is validated or no 
if ! validate_identifier "$table_name"; then
    echo "Error: Invalid table name."
    return 1
fi

#2- checking if the table is already existed or no and that will happened by 
#checking if the files existed or no by using the -e
#if there is atleast one file exs
#otherwise we will need to making validation about the table name 

#each table will be represented as 2 files putted directly in the db folder there is no folder for each table
#-e checks whether anything exists at that path, regardless of its type
if [[ -e "$target_folder/$table_name.data.json" || -e "$target_folder/$table_name.meta.json" ]]; then 
 echo "Error: Table '$table_name' already exists."
    return 1
fi

#asking the user to enter the number of col
local num_of_cols
read -rp "enter the number of cols you want them in the table " num_of_cols

#checking by using regex that the number of cols is number
if [[ ! "$num_of_cols" =~ ^[0-9]+$ ]]; then
    echo "Please enter a valid number."
    return 1
fi

#and the user must atleast enter 1 col
if (( num_of_cols < 1 )); then
    echo "A table must have at least one column (the primary key)."
    return 1
fi

#now asking the user to enter the pk name
#with giving him multiple chances 
while true; do
    local pk_col_name
    read -rp "Enter PK column name: " pk_col_name

    if ! validate_identifier "$pk_col_name"; then
        echo "Invalid column name. Try again."
        continue
    fi

    break
done

#now i will ask him to enter the type of it
#we will make the same for him in the pk col type
while true; do
    local pk_col_type
    read -rp "Enter PK column type (int/string): " pk_col_type

    if ! validate_data_type "$pk_col_type"; then
        echo "Invalid column type. Try again."
        continue
    fi

    break
done


#now i will need to store each col name to can check and to not accept more than one col
#hasing the same col name and i will also storing each col type too
#to just using that to store all and then write all information once in the end of the function in the meta file
local col_names=()
local col_types=()

#now adding the pk first thing
col_names+=("$pk_col_name")
col_types+=("$pk_col_type")

((num_of_cols--))

for ((i=1;i<=num_of_cols;i++));
do 

 echo "Column $((i+1)) of the table"

 # read a valid and unique column name with giving the user many chances to enter valid one
    while true; do
        local col_name
        read -rp "Enter column name: " col_name

        if ! validate_identifier "$col_name"; then
            echo "Invalid column name. Try again."
            continue
        fi

        if array_contains "$col_name" "${col_names[@]}"; then
            echo "Column already exists. Try another name."
            continue
        fi

        break
    done

# now we will need to make the same things exactly with the readng col type
    while true; do
        local col_type
        read -rp "Enter column type (int/string): " col_type

        if ! validate_data_type "$col_type"; then
            echo "Invalid column type. Try again."
            continue
        fi

        break
    done

#now if we reach here that meaning we can add them successfully
col_names+=("$col_name")
col_types+=("$col_type")
done

#now the last stpe is to making the 2 files and put the content of the meta data inside it
local data_file="$target_folder/$table_name.data.json"
local meta_file="$target_folder/$table_name.meta.json"

echo '[]' > "$data_file"

{
    echo "{"
    echo "  \"table_name\": \"$table_name\","
    echo "  \"num_of_columns\": ${#col_names[@]},"
    echo "  \"columns\": ["

    for ((i=0; i<${#col_names[@]}; i++)); do
        printf '    {"name": "%s", "type": "%s"}' \
            "${col_names[i]}" "${col_types[i]}"

        if (( i < ${#col_names[@]} - 1 )); then
            echo ","
        else
            echo
        fi
    done

    echo "  ]"
    echo "}"
} > "$meta_file"


echo "Table '$table_name' created successfully!"
return 0
}



drop_table(){

return 0
}




delete_row_from_table(){

return 0

}



update_row(){

return 0

}












connected_db_menu(){

local db_name="$1"
echo "welcome in your connected db $db_name"
echo "please select an option"
local PS3="Connected DB ($db_name) - Enter option: "
local db_full_path="$DB_ROOT"/"$db_name"
select option in "Create Table" "List Tables" "Drop Table" "Insert into Table" "Select From Table" "Delete From Table" "Update Row" "Retuen back to main menu"
do
case "${REPLY}" in
1)
	create_table "$db_full_path"
	;;
2)
	
	;;
3)
	drop_table
	;;
4)
	;;
5)
	;;
6)
	delete_row_from_table
    ;;
7)
	update_row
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
