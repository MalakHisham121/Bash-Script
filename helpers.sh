#!/bin/bash

#now after putting the shebang now cause there is many validations
# in most of the functions so we will make it function here 

#the function will take the name of the something we want to check about it
#and it is not need to know the type of this something
#will return 1 if the name is invalid and 0 if the name is valid
validate_identifier() {
    local name="$1"

    if [[ -z "$name" || ! "$name" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]]; then
        return 1
    fi

    return 0
}



# this to validate and checking the datatype of columns the user want
# it can be updated to be more flexable
validate_data_type() {
    local data_type="$1"

    case "$data_type" in
        int|string)
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}



# we will make a function that taking the fist arg the item we need to search about
#if the array containing this name or no
#and the rest or args will be the array items
array_contains(){
    local target_item="$1"
    shift # this to skip the first item and can iterate over hte remaining args which are the array items

    local item

    for item in "$@"; do
    if [[  "$item" == "$target_item"  ]]; then 
    return 0
    fi
    done

    #if we reach here that meaning the item not existed so return 1 cause it is not contains
    return 1
}


# we will need to make a function that validate the table name 
# and check if the table name existed or no 
# and checking if both table files existed or no
validate_table_files() {
    local db_folder="$1"
    local table_name="$2"

    #first think we will need to check if the table name valid or no
    if ! validate_identifier "$table_name"; then
        echo "invalid table name."
        return 1
    fi

    # then we will need to check if the table existed or no
    # and that meaning if both files existed that meaning the table existed 
    local data_file="$db_folder/$table_name.data"
    local meta_file="$db_folder/$table_name.meta"

    
    if [[ ! -f "$data_file" || ! -f "$meta_file" ]]; then
        echo "Table '$table_name' does not exist or its files are incomplete."
        return 1
    fi

    return 0
}


# we will make a function that if the user enter a value for a specific col
#to check if this entered val is consistent and valid based on the col type or no


#so this function takes 2 args the first is the value and the col type we want to check about it 
validate_column_value() {
    local value="$1"
    local col_type="$2"

    case "$col_type" in
        int)
            if [[ ! "$value" =~ ^-?[0-9]+$ ]]; then
                echo "Error: Value must be a valid integer."
                return 1
            fi
            ;;

        string)
            if [[ "$value" == *:* ]]; then
                echo "Error: String value cannot contain ':'."
                return 1
            fi
            ;;

        *)
            echo "Error: Unknown column type '$col_type'."
            return 1
            ;;
    esac

    return 0
}