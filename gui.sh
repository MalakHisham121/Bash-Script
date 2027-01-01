#!/bin/bash
#we will just need to source the menu file cause it is already inside it sourcing the other files
source ./menu.sh








#  ---------------------- CONNECTED DB MENU GUI
gui_connected_db_menu() {

    local db_name="$1"
    local db_full_path="$DB_ROOT/$db_name"

    while true
    do
        local choice

        choice=$(zenity --list \
            --title="Database: $db_name" \
            --text="Choose an operation:" \
            --column="Database Operations" \
            "Create Table" \
            "List Tables" \
            "Drop Table" \
            "Insert into Table" \
            "Select From Table" \
            "Delete From Table" \
            "Update Row" \
            "Return to Main Menu" \
            --width=800 \
            --height=650)

        # User pressed Cancel or closed the menu
        if [[ $? -ne 0 || -z "$choice" ]]; then
            break
        fi

        case "$choice" in

            "Create Table")
                gui_create_table "$db_full_path"
                ;;

            "List Tables")
                local tables
                tables=$(list_tables "$db_full_path")

                zenity --info \
                    --title="Tables in $db_name" \
                    --text="$tables" \
                    --width=800
                ;;

            "Drop Table")
                gui_drop_table "$db_full_path"
                ;;

            "Insert into Table")
                gui_insert_row "$db_full_path"
                ;;

            "Select From Table")
                gui_select_from_table "$db_full_path"
                ;;

            "Delete From Table")
                gui_delete_row "$db_full_path"
                ;;

            "Update Row")
                gui_update_row "$db_full_path"
                ;;

            "Return to Main Menu")
                break
                ;;

        esac
    done
}


gui_create_table() {

    local db_full_path="$1"
    local table_name
    local num_of_cols
    local col_name
    local col_type

    # Get table name
    table_name=$(zenity --entry \
        --title="Create Table" \
        --text="Enter table name:" \
        --width=800) || return 0

    if [[ -z "$table_name" ]]; then
        zenity --error --text="Table name cannot be empty." --width=800
        return 1
    fi

    if ! validate_identifier "$table_name"; then
        zenity --error --text="Invalid table name." --width=800
        return 1
    fi

    # Check whether table already exists
    if [[ -e "$db_full_path/$table_name.data" ||
          -e "$db_full_path/$table_name.meta" ]]; then
        zenity --error \
            --text="Table '$table_name' already exists." \
            --width=800
        return 1
    fi

    # Get number of columns
    num_of_cols=$(zenity --entry \
        --title="Create Table" \
        --text="Enter number of columns (including the Primary Key):" \
        --width=800) || return 0

    if [[ ! "$num_of_cols" =~ ^[0-9]+$ ]] || (( num_of_cols < 1 )); then
        zenity --error \
            --text="Please enter a valid number. A table needs at least one column." \
            --width=800
        return 1
    fi

    local col_defs=()
    local col_names=()

    # Collect columns one by one
    for ((i=1; i<=num_of_cols; i++))
    do
    #so that meaning the first one which is the pk
        if (( i == 1 )); then
            col_name=$(zenity --entry \
                --title="Primary Key" \
                --text="Enter Primary Key column name:" \
                --width=800) || return 0
        else
            col_name=$(zenity --entry \
                --title="Column $i" \
                --text="Enter column name:" \
                --width=800) || return 0
        fi

        if ! validate_identifier "$col_name"; then
            zenity --error \
                --text="Invalid column name: '$col_name'." \
                --width=800
            return 1
        fi

        if array_contains "$col_name" "${col_names[@]}"; then
            zenity --error \
                --text="Column '$col_name' already exists." \
                --width=800
            return 1
        fi

        col_names+=("$col_name")

        col_type=$(zenity --list \
            --title="Column Type" \
            --text="Choose the type for '$col_name':" \
            --column="Available Types" \
            "int" \
            "string" \
            --width=800 \
            --height=300) || return 0

        if ! validate_data_type "$col_type"; then
            zenity --error \
                --text="Invalid column type." \
                --width=800
            return 1
        fi

        col_defs+=("$col_name:$col_type")
    done

    # Call the shared core function
    if create_table_core "$db_full_path" "$table_name" "${col_defs[@]}"; then
        zenity --info \
            --title="Success" \
            --text="Table '$table_name' created successfully." \
            --width=800
    else
        zenity --error \
            --title="Create Table Failed" \
            --text="Could not create table '$table_name'." \
            --width=800
        return 1
    fi
}


gui_drop_table() {

    local db_full_path="$1"
    local table_name

    table_name=$(zenity --entry \
        --title="Drop Table" \
        --text="Enter table name to delete:" \
        --width=800) || return 0

    if [[ -z "$table_name" ]]; then
        zenity --error --text="Table name cannot be empty." --width=800
        return 1
    fi

    if ! validate_identifier "$table_name"; then
        zenity --error --text="Invalid table name." --width=800
        return 1
    fi

    if [[ ! -e "$db_full_path/$table_name.data" &&
          ! -e "$db_full_path/$table_name.meta" ]]; then
        zenity --error \
            --text="Table '$table_name' does not exist." \
            --width=800
        return 1
    fi

    if zenity --question \
        --title="Confirm Deletion" \
        --text="Are you sure you want to delete table '$table_name'?" \
        --width=800
    then
        if drop_table "$db_full_path" "$table_name" "yes"; then
            zenity --info \
                --title="Success" \
                --text="Table '$table_name' deleted successfully." \
                --width=800
        else
            zenity --error \
                --title="Error" \
                --text="Could not delete table '$table_name'." \
                --width=800
        fi
    fi
}


#  ---------------------- INSERT ROW GUI
gui_insert_row() {
    local db_full_path="$1"
    local table_name column col_name col_type value last_id row
    local columns=()

    table_name=$(zenity --entry --title="Insert Row" \
        --text="Enter table name:" --width=800) || return 0

    if ! validate_identifier "$table_name" || ! validate_table_files "$db_full_path" "$table_name"; then
        zenity --error --text="Invalid or missing table." --width=800
        return 1
    fi

    local data_file="$db_full_path/$table_name.data"
    local meta_file="$db_full_path/$table_name.meta"

    # The PK is generated automatically
    last_id=$(cut -d : -f1 "$data_file" | sort -n | tail -n 1)
    row=$(( ${last_id:-0} + 1 ))

    mapfile -t columns < <(tail -n +4 "$meta_file")
    for column in "${columns[@]}"; do
        IFS=: read -r col_name col_type <<< "$column"
        while true; do
            value=$(zenity --entry --title="Insert Row" \
                --text="Enter value for '$col_name' ($col_type):" --width=800) || return 0
            if [[ "$value" != *:* ]] && validate_column_value "$value" "$col_type"; then
                break
            fi
            zenity --error --text="Invalid value for '$col_name'." --width=800
        done
        row+=":$value"
    done

    if printf '%s\n' "$row" >> "$data_file"; then
        zenity --info --text="Row inserted successfully." --width=800
    else
        zenity --error --text="Could not insert the row." --width=800
    fi
}


#  ---------------------- SELECT GUI
gui_select_from_table() {
    local db_full_path="$1"
    local table_name id result

    table_name=$(zenity --entry --title="Select From Table" \
        --text="Enter table name:" --width=800) || return 0

    if ! validate_identifier "$table_name" || ! validate_table_files "$db_full_path" "$table_name"; then
        zenity --error --text="Invalid or missing table." --width=800
        return 1
    fi

    id=$(zenity --entry --title="Select From Table" \
        --text="Enter PK value, or leave empty to show all rows:" --width=800) || return 0

    if result=$(select_from_table "$db_full_path" "$table_name" "$id"); then
        printf '%s\n' "$result" | zenity --text-info --title="$table_name" \
            --font="monospace" --width=800 --height=500
    else
        zenity --error --no-markup --text="$result" --width=800
    fi
}


#  ---------------------- DELETE ROW GUI
gui_delete_row() {
    local db_full_path="$1"
    local table_name pk result

    table_name=$(zenity --entry --title="Delete Row" \
        --text="Enter table name:" --width=800) || return 0

    if ! validate_identifier "$table_name" || ! validate_table_files "$db_full_path" "$table_name"; then
        zenity --error --text="Invalid or missing table." --width=800
        return 1
    fi

    pk=$(zenity --entry --title="Delete Row" \
        --text="Enter the PK value of the row to delete:" --width=800) || return 0

    zenity --question --text="Delete the row with PK '$pk'?" --width=800 || return 0

    if result=$(delete_row_from_table "$db_full_path" "$table_name" "$pk"); then
        zenity --info --no-markup --text="$result" --width=800
    else
        zenity --error --no-markup --text="$result" --width=800
    fi
}


#  ---------------------- UPDATE ROW GUI
gui_update_row() {
    local db_full_path="$1"
    local table_name pk line_num column col_name col_type value row
    local columns=()

    table_name=$(zenity --entry --title="Update Row" \
        --text="Enter table name:" --width=800) || return 0

    if ! validate_identifier "$table_name" || ! validate_table_files "$db_full_path" "$table_name"; then
        zenity --error --text="Invalid or missing table." --width=800
        return 1
    fi

    local data_file="$db_full_path/$table_name.data"
    local meta_file="$db_full_path/$table_name.meta"
    local temp_file="$db_full_path/$table_name.tmp"

    pk=$(zenity --entry --title="Update Row" \
        --text="Enter the PK value of the row to update:" --width=800) || return 0

    line_num=$(awk -F: -v id="$pk" '($1 "") == (id "") { print NR; exit }' "$data_file")
    if [[ -z "$line_num" ]]; then
        zenity --error --text="This PK value does not exist." --width=800
        return 1
    fi

    row="$pk"
    mapfile -t columns < <(tail -n +4 "$meta_file")
    for column in "${columns[@]}"; do
        IFS=: read -r col_name col_type <<< "$column"
        while true; do
            value=$(zenity --entry --title="Update Row" \
                --text="Enter new value for '$col_name' ($col_type):" --width=800) || return 0
            if [[ "$value" != *:* ]] && validate_column_value "$value" "$col_type"; then
                break
            fi
            zenity --error --text="Invalid value for '$col_name'." --width=800
        done
        row+=":$value"
    done

    if {
        head -n $((line_num - 1)) "$data_file"
        printf '%s\n' "$row"
        tail -n +$((line_num + 1)) "$data_file"
    } > "$temp_file" && mv -- "$temp_file" "$data_file"; then
        zenity --info --text="Row updated successfully." --width=800
    else
        rm -f -- "$temp_file"
        zenity --error --text="Could not update the row." --width=800
    fi
}




#  ---------------------- SQL MODE GUI
gui_sql_mode() {
    local current_db="" query lower w1 w2 w3 w4 input answer output
    local table pk data_file before after

    while true; do
        query=$(zenity --entry --title="SQL Mode" \
            --text="sql [$current_db]>  (type exit to leave)" --width=800) || return 0

        query=${query%;}
        lower=${query,,}
        [[ "$lower" == "exit" ]] && return 0
        read -r w1 w2 w3 w4 _ <<< "$query"

        # sql_mode forgets the database between calls, so we select it again each time
        input="$query"
        [[ -n "$current_db" ]] && input="use $current_db"$'\n'"$query"

        # table name used by insert, select and delete
        table=""
        case "$lower" in
            "insert into "*|"delete from "*) table=${w3%%(*} ;;
            "select * from "*) table=$w4 ;;
        esac

        # WHERE is allowed only on the primary key
        if [[ -n "$current_db" && -f "$DB_ROOT/$current_db/$table.meta" && "$lower" =~ \ where\ +([^ =]+) ]]; then
            pk=$(sed -n '3p' "$DB_ROOT/$current_db/$table.meta" | cut -d: -f1)
            if [[ "${BASH_REMATCH[1]}" != "${pk,,}" ]]; then
                zenity --error --text="WHERE works only on the primary key ($pk)." --width=800
                continue
            fi
        fi

        if [[ "$lower" == "delete from "* && -n "$current_db" ]]; then
            zenity --question --text="Run this delete?" --width=800 || continue
        elif [[ "$lower" == "drop table "* && -n "$current_db" && -e "$DB_ROOT/$current_db/$w3.data" ]]; then
            answer="n"
            zenity --question --text="Delete table '$w3'?" --width=800 && answer="y"
            input+=$'\n'"$answer"
        elif [[ "$lower" == "drop database "* && -d "$DB_ROOT/$w3" ]]; then
            zenity --question --text="Delete database '$w3'?" --width=800 || continue
        fi

        # count rows before, to know if the insert really happened
        data_file="$DB_ROOT/$current_db/$table.data"
        before=0
        [[ -f "$data_file" ]] && before=$(wc -l < "$data_file")

        output=$(printf '%s\nexit\n' "$input" | sql_mode 2>&1 | grep -v "bye :)")

        if [[ "$lower" == "insert into "* && -n "$current_db" ]]; then
            after=0
            [[ -f "$data_file" ]] && after=$(wc -l < "$data_file")
            if (( after > before )); then
                output="Row inserted successfully."
            else
                output="Insert failed."$'\n'"$output"
            fi
        elif [[ "$lower" == "use "* && -d "$DB_ROOT/$w2" ]]; then
            current_db="$w2"
            output="Using database '$w2'."
        elif [[ "$lower" == "drop database "* && "$w3" == "$current_db" && ! -d "$DB_ROOT/$w3" ]]; then
            current_db=""
        fi

        printf '%s\n' "${output:-Done (no output).}" |
            zenity --text-info --title="Result" --font="monospace" --width=800 --height=400
    done
}









gui_main_menu() {


#we need to making the menu appearng all the time so we will need to wrap all of that in while true
while true
do

    local choice
    choice=$(zenity --list \
        --title="Bash DBMS" \
        --text="Welcome to Bash DBMS. Choose an operation:" \
        --column="Main Menu" \
        "Create Database" \
        "List Database" \
        "Connect Database" \
        "Drop Database" \
        "SQL Mode" \
        "Exit" \
        --width=800 \
        --height=650)

    echo "Selected: $choice"


# now we will need to make a check about the choice the user entered
case "$choice" in
    "Create Database")
    # now we will need to appeaing the another screen to enter the name 
while true
do
    
    
    local answer
        answer=$(zenity --entry \
            --title="Create Database" \
            --text="Enter database name:" \
            --width=800)
            
#if the user press cancel so we will return back to the main menu
#and if the user press cancel that meaning the zenity command fails with non zero code thats why we will check using it
        if [[ $? -ne 0 ]]; then
        break
         fi

         #and if the user enter emoty string we will give him another chance
        if [[  -z "$answer"  ]];then
        zenity --error \
            --title="Invalid Input" \
            --text="Database name cannot be empty."  --width=800
        continue
        fi


            if create_database "$answer"; then
                        zenity --info \
                            --title="Success" \
                            --text="Database '$answer' created successfully." --width=800
                        break
                    else
                        zenity --error \
                            --title="Error" \
                            --text="Could not create database '$answer'. Check the name or whether it already exists." --width=800
                    fi
        
        
done  
        ;;






    "List Database")
        
         local dbs

        dbs=$(list_databases)

        if [[ -z "$dbs" ]]; then
            zenity --info \
                --title="Databases" \
                --text="No databases found." --width=800
        else
            zenity --info \
                --title="Databases" \
                --text="Existing databases:\n$dbs" --width=800
        fi

        ;;






    "Connect Database")
while true
do

local db_name
        db_name=$(zenity --entry \
            --title="Connect Database" \
            --text="Enter database name:" \
            --width=800)

        if [[ $? -ne 0 ]]; then
        break
         fi

         #and if the user enter emoty string we will give him another chance
        if [[  -z "$db_name"  ]];then
        zenity --error \
            --title="Invalid Input" \
            --text="Database name cannot be empty." --width=800
        continue
        fi

        if connect_database "$db_name"; then
        #if the connect to the db done correctly we will need to appear for the user the second gui menu rather than the cli one

           gui_connected_db_menu "$db_name"
           break
        else
            zenity --error \
                --title="Connection Failed" \
                --text="Database '$db_name' does not exist. Please try again." --width=800
        fi




done
        ;;






    "Drop Database")
    while true
    do
        local db_name

        db_name=$(zenity --entry \
            --title="Drop Database" \
            --text="Enter database name to delete:" \
            --width=800)

        if [[ $? -ne 0 ]]; then
            break
        fi

        if [[ -z "$db_name" ]]; then
            zenity --error \
                --title="Invalid Input" \
                --text="Database name cannot be empty."
            continue
        fi

        if [[ ! -d "$DB_ROOT/$db_name" ]]; then
            zenity --error \
                --title="Database Not Found" \
                --text="Database '$db_name' does not exist. Try again."
            continue
        fi

        if zenity --question \
            --title="Confirm Deletion" \
            --text="Are you sure you want to delete '$db_name'?" \
            --width=800; then

            if drop_database "$db_name"; then
                zenity --info \
                    --title="Success" \
                    --text="Database '$db_name' deleted successfully."
                break
            else
                zenity --error \
                    --title="Error" \
                    --text="Failed to delete database '$db_name'."
            fi
        else
            # User cancelled the confirmation
            break
        fi
    done
        ;;
    "SQL Mode")
         gui_sql_mode
        ;;
    "Exit")
        exit 0
        ;;
    "")
        echo "Menu closed or cancelled"
        return 0
        ;;
esac
done



}


gui_main_menu