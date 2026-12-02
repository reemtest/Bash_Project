#! /usr/bin/bash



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

while true
do
        show_menu

	read -p "Choose number from 1 to 5 " ans
	case $ans in
		1)echo "Not implemented";;
		2)echo "Not implemented";;
		3)echo "Not implemented";;
		4)echo "Not implemented";;
		5) break;;
		*)echo "Invalid! Enter number from 1 to 5";;

	esac
done
