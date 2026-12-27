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