#!/bin/bash


#this file will appear the menu of the main functions that the user can make on the connected db so we will need
#to know the connected db name



#--------------------------------                                         CREATE TABLE FUNCTION ------------------------
function create_table_core(){
local target_folder="$1"
local table_name="$2"
shift 2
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
if [[ -e "$target_folder/$table_name.data" || -e "$target_folder/$table_name.meta" ]]; then 
 echo "Error: Table '$table_name' already exists."
    return 1
fi


#and the user must atleast enter 1 col
if (( "$#" < 1 )); then
    echo "A table must have at least one column (the primary key)."
    return 1
fi

#now the last stpe is to making the 2 files and put the content of the meta data inside it
local data_file="$target_folder/$table_name.data"
local meta_file="$target_folder/$table_name.meta"

: > "$data_file"

{
    echo "table_name:$table_name"
    echo "columns:$#"

    for col in "$@"; do
        echo "$col"
    done
} > "$meta_file"
}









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
if [[ -e "$target_folder/$table_name.data" || -e "$target_folder/$table_name.meta" ]]; then 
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

    local cols=()
    for ((i=0; i<${#col_names[@]}; i++)); do
	    cols+=("${col_names[i]}:${col_types[i]}")
    done


create_table_core "$target_folder" "$table_name" "${cols[@]}"

echo "Table '$table_name' created successfully!"
return 0
}




#--------------------------------                               DROP TABLE FUNCTION ------------------------








drop_table(){


#first getting the tabla name

local db_connected_folder="$1"


local table_name="$2"
if [[ -z "$table_name" ]]; then
	read -rp "enter the table name you want ot delete it: " table_name
fi
#first checking that the table name is valid
if ! validate_identifier "$table_name";then
echo "invalid table name "
return 1
fi

#now then we will need to ensure if the table existed or no
#if there is a
local data_file="$db_connected_folder/$table_name.data"
local meta_file="$db_connected_folder/$table_name.meta"
if [[ ! -e "$data_file" && ! -e "$meta_file" ]]; then 
 echo "Table '$table_name' not existd so you cannot drop this table"
 echo "ENTER VALID EXISTED TABLE NAME"
    return 1
fi

shift 2
#عشان الديموقراطيه و كده 
  local confirm="$1"

    if [[ -z "$confirm" ]]; then
        read -rp "Are you sure you want to delete this table? (y/n): " confirm
    fi

    case "$confirm" in
        yes|y|Y)
		   
		#if there is meta file existed and the data not existed or vice versa i will delete the another existed one
		if [[ -e "$data_file" ]];then 
	 #the -- in rm to make it know that the data after it will be file names not opton for the rm command
	 			if rm -- "$data_file" ; then 
				echo ""$data_file" deleted successfully "
				else
				echo " failed to delete "$data_file"  "
				fi
		fi

		if [[ -e "$meta_file"  ]]; then
				if rm -- "$meta_file" ; then 
				echo ""$meta_file" deleted successfully "
				else
				echo " failed to delete "$meta_file"  "
				fi
		fi
      
	;;

	n|N)
            echo "Table deletion cancelled."
            return 0   
			;;
    *)
	echo "invalid choice "
	return 1
	;;


	esac

#if we reaching here that meaning that we done successfully the table drop
	echo "table "$table_name" deleted successfully "
	  return 0

}





#--------------------------------                               DROP ROW FROM TABLE  ------------------------






delete_row_from_table(){


#  انتي اي كلام اه اه اه انتي اي كلامممم انتي اي كلااااااااااااااااااااااااااااااااااااااام

#first thing we will need to check if the pk is not eixsted so we will return an error

#now the first colum is the pk so we will need to get its only content and thats by using cut

local data_file="$1/$2.data"
local temp_file="$1/$2.tmp"
#just for more professional i will check if the data file existed or no
if ! validate_table_files "$1" "$2" ; then 
return 1
fi


#otherwise we will read from the data file and will use the input redirection as an input for reading
#now what happened is that the read in each iteration will read each row value and put it in the pk_value
typeset -i counter=0

while read -r pk_value
do
counter=$((counter+1))

	if [ "$pk_value" == "$3" ];then
	#that meaning we found the number of row so now we can just update the data with the new content after delete this row
	#and then return 0
	head -n $((counter-1)) "$data_file" > "$temp_file" || return 1
	tail -n +$((counter+1))  "$data_file" >> "$temp_file" || return 1 
	#then i will need to relace the temp content in the data file content and delete the temp
	# we can use the mv command which will rename the temp
		if mv -- "$temp_file" "$data_file" ; then
		#if it is done correctly just echo and exit
		echo "row with PK '$3' deleted successfully."
		return 0
		else 
		echo "Failed to update the data file."
		#and deleting what we made to not making problems later 
		rm -f -- "$temp_file"
		return 1
		fi
	fi
#this something meaning the command of the cut will run and its output will entered for the while read as an input
done < <(cut -d ":" -f1 "$data_file" )


#otherwise if we reach here that meaning that the entered pk value is not existed
echo "this pk value "$3" not existd \n"
return 1

}





#--------------------------------                               UPDATE ROW IN TABLE  ------------------------


update_row(){


# قد لمعت عيناااااه بالعزم انتفضت يمناه في هدوء الليللللللل كونان ااااه كونان 

# first thing we will need to make some validation

if ! validate_table_files "$1" "$2" ; then 
return 1
fi

#now if we reahcing here that meaning the things now is valid so we can start working
local data_file="$1/$2.data"
local meta_file="$1/$2.meta"
local temp_file="$1/$2.tmp"

typeset -i counter=0

while IFS= read -r pk_val
do
counter=$((counter + 1))

	if [ "$pk_val" == "$3" ]; then 
        #so here we will start readnig the meta file things and startng another loop to making the user enter each col new val to makeing the new updated row
        local new_row="$3" # we will start with the pk cause it will not ever be changed 
		
		while IFS=: read -r col_name col_type || [[ -n "$col_name" ]];
		do
		
		#asking the user to enter the new valud for this current col
        	local updated_col_val


		#for user experience we will give it many choices  until he enter a valid col val
			while true
			do
				read -rp "enter the new val for "$col_name" ("$col_type") " updated_col_val </dev/tty
				#we will need to check and validate that the new value is consistent with this col defined type
			    if validate_column_value "$updated_col_val" "$col_type"; then 
					break
				fi
			done

			#now we ensured that the entered value s valid so we will add it in the new row
			new_row+=":$updated_col_val"
		done < <(tail -n +4 "$meta_file")


		#after finishing the construction of the new row 
		head -n $((counter-1)) "$data_file" > "$temp_file" || return 1
		echo "$new_row" >> "$temp_file" || return 1
		tail -n +$((counter+1)) "$data_file" >> "$temp_file" || return 1

		#now making the rename
		if mv -- "$temp_file" "$data_file" ; then 
			echo "Row with PK '$3' updated successfully."
			return 0
		else 
			echo "Failed to update the data file."
			rm -f -- "$temp_file"
			return 1
		fi


	fi






done < <(cut -d ":" -f1 "$data_file")

#if we reaching here that meaing the pk not found so just tell the user 

echo "PK value '$3' does not exist."
return 1
}



function list_tables(){
	local found=0
	for table in "$1"/*.data;
	do 	[[ -e "$table" ]] || continue # check if db is empty or has at least one table 
		filename="${table##*/}"
		name="${filename%.data}"
		echo "$name"
		found=1
	done
	if (( found == 0 ));then
		echo "No tables found."
	fi


}

function insert_row_core(){
local target_folder="$1"
local table_name="$2"
shift 2
local col_vals=("$@")
validate_table_files "$target_folder" "$table_name" || return 1
local meta_file="$target_folder/$table_name.meta"
local data_file="$target_folder/$table_name.data"


	local last_id=$(cut -d : -f1 "$data_file" | sort -n | tail -n 1)
	local next_id=$(( ${last_id:-0} + 1 ))
	local row="$next_id"
	local i=0
	while IFS=: read -r col_name col_type || [[ -n "$col_name" ]];
	do
		local val="${col_vals[i]}"
		validate_column_value "$val" "$col_type" || return 1
		row+=":$val"
		((i++))
	done < <(tail -n +4 "$meta_file")
	if (( ${#col_vals[@]} != i ));then
	echo "Error: expected $i values, got ${#col_vals[@]}."
	return 1
	fi
	
	echo "$row" >> "$data_file"


}






function insert_row (){
	validate_table_files "$1" "$2" || return 1
	local meta_file="$1"/"$2".meta
	local data_file="$1"/"$2".data


	local vals=()
	echo "Enter following values -PK will auto-set ~ "
	while IFS=: read -r col_name col_type || [[ -n "$col_name" ]];
	do
		while true; do
			
		read -rp "Enter $col_name ($col_type): " x </dev/tty # this to redirect the read to read from user input temporarily 
		validate_column_value "$x" "$col_type" || continue

		break
		done
		vals+=("$x")

	
	done < <(tail -n +4 "$meta_file")

	insert_row_core "$1" "$2" "${vals[@]}"
}




function select_from_table(){
	validate_table_files "$1" "$2" || return 1
	local meta_file="$1"/"$2".meta
	local data_file="$1"/"$2".data
	
	
	local id="$3"
	local header=$(awk -F ':' 'NR >=3 { printf "%s%s", (NR>3 ? ":" : ""), $1 }' "$meta_file")
	local rows
	if [[ -z "$id" || "$id" == "." || "$id" == "*" ]] ; then
		rows=$(cat "$data_file")
	else
		rows=$(awk -F ':' -v id="$id" '$1 == id' "$data_file")
		if [[ -z "$rows" ]]; then
			echo "No record found with id ($id)"
			return 1
		fi
	fi

	{ echo "$header"; echo "$rows"; } | column -t -s ':'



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
2)	list_tables "$db_full_path"
	
	;;
3)
	drop_table  "$db_full_path"
	;;
4) 	
	local table_name
	read -rp "enter the table name you want to insert row on it: " table_name
	insert_row "$db_full_path" "$table_name"
	;;
5)
	local table_name
	local id
	read -rp "enter the table name you want to insert row on it: " table_name
	read -rp "enter id you want to search in or (. or *) to select all: " id
        select_from_table "$db_full_path" "$table_name" "$id"
	;;
6)
local table_name
local deleted_row_pk
read -rp "enter the table name you want to delete form it " table_name
read -rp "enter the pk value of the row you want to delet it" deleted_row_pk


	delete_row_from_table "$db_full_path" "$table_name" "$deleted_row_pk"
    ;;
7)
local table_name
local updated_row_pk
read -rp "enter the table name you want to update row on it " table_name
read -rp "enter the pk value of the row you want to update it" updated_row_pk


	update_row "$db_full_path" "$table_name" "$updated_row_pk"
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
