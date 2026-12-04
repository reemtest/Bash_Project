#! /usr/bin/bash
SCRIPT_DIR=$( cd "$(dirname "$0")" && pwd )
DB_ROOT="$SCRIPT_DIR/Databases"
mkdir -p "$DB_ROOT"


function show_menu(){
        echo "===================================================="
        echo "Bash DBMS - Main Menu"
        echo "===================================================="
        echo "1)Create Database"
        echo "2)List Databases"
        echo "3)Connect to Database"
        echo "4)Drop Database"
        echo "5)Exit"
        echo "----------------------------------------------------"
}


function create_database(){

	read -p "Enter the name of the Database " name
        if [ -z "$name" ]
        then
           echo "Empty Name,Please enter an appropriate name"

        elif [[ ! "$name" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]
        then echo "The "$name" should starts with letters or underscore and contains letters or numbers"     

        elif [ -d "$DB_ROOT/$name" ]
	then
           echo "Database $name already exists" 
        else
           if mkdir "$DB_ROOT/$name";
           then
	     echo "Database $name has been created successfully"
           else
             echo "Database cannot be created"
           fi
	fi
}


function list_databases(){
        counter=0
	for item in "$DB_ROOT"/*/
           do
              if [ -d "$item" ] 
                then
                  echo "$(basename "$item")" 
                  ((counter++))
              fi
           done
        if [ "$counter" -eq 0 ]
          then
            echo "No databases found"
        fi
}


function connect_databases(){
     read -p "Enter the name of Database " nm 
     if [ -z "$nm" ]
        then
           echo "Empty Name,Please enter an appropriate name"
      elif ! [ -d "$DB_ROOT/$nm" ]
        then
           echo "Database $nm doesn't exist" 

      else
           CURRENT_DB="$DB_ROOT/$nm"
           echo "$CURRENT_DB" 
           echo "Connected to $nm"
      fi
}

while true
do
        show_menu

	read -p "Choose number from 1 to 5 " ans
	case $ans in
		1) create_database;;
		2) list_databases;;
		3) connect_databases;;
		4)echo "Not implemented";;
		5) break;;
		*)echo "Invalid! Enter number from 1 to 5";;

	esac
done
