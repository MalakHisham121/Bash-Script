#!/usr/bin/bash
DB_ROOT="./databases"
if [[ ! -d "$DB_ROOT" ]]; then
    mkdir -p "$DB_ROOT"
    bash "./seed.sh"
fi


. "./helpers.sh"
. "./db_menu.sh"
. "./menu.sh"

main_menu 
