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
        local name
	read -p "Enter the name of the Database " name
        if [ -z "$name" ]
        then
           echo "Empty Name,Please enter an appropriate name"

        elif [[ ! "$name" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]
        then echo "The $name should starts with letters or underscore and contains letters or numbers"     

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
        local counter item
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

function create_table(){

        local tname col cname ctype ispk key dup n i haspk
        local -a names lines
        read -p "Enter the name of the table " tname
        if [ -z "$tname" ]
        then
           echo "Empty Name,Please enter an appropriate name"
        elif [[ ! "$tname" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]
        then 
	    echo "The $tname should starts with letters or underscore and contains letters or numbers"
        
         elif [ -f "$CURRENT_DB/${tname}_metadata" ]
         then
           echo "Table $tname already exists" 
         else
           read -p "What is the number of columns in the table? " col
           if [[ ! "$col" =~ ^[1-9][0-9]*$ ]] 
           then
             echo "Number of columns should be a positive whole number"
           else
             names=()
             lines=()
             haspk=0
           
            
             for ((i=1; i<=col; i++))
             do
               key=no
               while true
               do
               	   read -p "Enter the name of the col $i " cname
                   if [[ ! "$cname" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]
                     then
                        echo "The $cname should start with letters or underscore and contain letters or numbers"
                    else
                        dup=0
                        for n in "${names[@]}"
                         do
                          if [ "$cname" == "$n" ]
                            then
                              dup=1
                          fi
                         done
                         if [ "$dup" -eq 1 ]
                           then
                               echo "Column name already used"
                         else
                          names+=("$cname")
                          echo "Column $i name $cname"
                          break
                         fi
                    fi
               done
               while true
                      do
                       read -p "Enter the datatype of column $i (int/string) " ctype
                       if [[ "$ctype" == "int" || "$ctype" == "string" ]]
                         then
                         break
                       else
                         echo "The columns datatypes should be int or string"
                       fi
                      done
            
             if [[ $haspk -eq 0 ]]
               then
                 read -p "Is column $i the primary key? (y/n) " ispk
                 if [[ "$ispk" == [Yy] ]]
                  then
                   key=pk
                   haspk=1
                 fi
             fi
             lines+=("$cname;$ctype;$key")
           done
        
       
           if [[ $haspk -eq 0 ]]
             then
             echo "A table must have a primary key" 
           else
            if touch "$CURRENT_DB/${tname}_data" && printf '%s\n' "${lines[@]}" > "$CURRENT_DB/${tname}_metadata"
            then
             echo "Table $tname created successfully"
            else
             echo "Table cannot be created"
            fi 
           fi
       fi
     fi   
}

function list_tables(){

        local counter item fname
        counter=0
        for item in "$CURRENT_DB"/*_metadata
           do
              if [ -f "$item" ] 
                then
                  fname="$(basename "$item")"
                  echo "${fname%_metadata}"
                  ((counter++))
              fi
           done
        if [ "$counter" -eq 0 ]
          then
            echo "No tables found"
        fi
}

function drop_table(){

        local t conf
        read -p "Enter the name of table " t
        if [ -z "$t" ]
          then
            echo "Empty Name,Please enter an appropriate name"

        elif ! [ -f "$CURRENT_DB/${t}_metadata" ]
        then
           echo "Table $t doesn't exist"
        else
           read -p "Are you sure?(Y/N) " conf
           if [[ $conf == [Yy] ]]
            then 
              if rm "$CURRENT_DB/${t}_metadata" "$CURRENT_DB/${t}_data"
                then
                echo "Table $t dropped successfully"
              else 
                echo "Table cannot be dropped"
              fi
           else 
            echo "Cancelled"
           fi
       fi
}

function insert_into_table(){

        local t cname ctype ckey metafile val ok pos line
        local -a values meta 
        values=() 
        pos=0

	read -p "Enter the name of the table you want to insert in " t
        if [ -z "$t" ]
          then 
             echo "Empty Name,Please enter an appropriate name"
        elif ! [ -f "$CURRENT_DB/${t}_metadata" ]
         then
             echo "This table $t doesn't exist"
        else

         metafile="$CURRENT_DB/${t}_metadata"
         mapfile -t meta < "$metafile"
         for line in "${meta[@]}"
          do 
           ((pos++))
           IFS=';' read -r cname ctype ckey <<< "$line"
          
           while true
            do
            read -p "Enter $cname ($ctype): " val
            ok=0
            if [ "$ctype" == int ]
             then 
		if [[ "$val" =~ ^[0-9]+$ ]]
                then
                       ok=1 
                       
                else
                    echo "Invalid value for $cname: it should be only digits" 
                fi

            elif [ "$ctype" == string ]
             then 
                if [[ -z "$val" || "$val" == *";"* || "$val" =~ ^[0-9] ]]
                then 
                    echo "Invalid value for $cname: it cannot be empty, contain ;, or start with a digit"
                else
                    ok=1
                    
                fi
	     fi
            
             if [ "$ok" -eq 1 ]
               then 
                 if [ "$ckey" == "pk" ] && cut -d';' -f "$pos" "$CURRENT_DB/${t}_data" | grep -qxF -- "$val"
                 then
                    echo "key already exists"

                 else
                    break
                 fi
              fi

              done   
	     values+=("$val")
             done
               line=$(IFS=';';echo "${values[*]}")
               if echo "$line" >> "$CURRENT_DB/${t}_data"
               then
                 echo "Row inserted successfully"
               else
                 echo "Cannot insert the row"
               fi   
  
        fi
 
}

function select_from_table(){

	local name header chos col num val
	read -p "Enter the name of the table " name

	if [ -z "$name" ]
         then
           echo "Empty Name,Please enter an appropriate name"

        elif ! [ -f "$CURRENT_DB/${name}_metadata" ]
         then
           echo "This table $name doesn't exist"
        
        else
           echo "===================================================="
           echo "1) Show all rows"
           echo "2) Show rows matching a condition"
           echo "===================================================="
           read -p "Choose number from 1 or 2: " chos
           header=$(cut -d';' -f1 "$CURRENT_DB/${name}_metadata" | paste -sd';') 
  
          if [[ ! "$chos" =~ ^[0-9]+$ ]]
          then
           echo "Error: please enter 1 or 2"
        
          elif [ "$chos" -eq 1 ]
           then                   
           if [ -s "$CURRENT_DB/${name}_data" ]
           then
             
            { echo "$header"; cat "$CURRENT_DB/${name}_data"; } | column -t -s';'
           else
            echo "$header"
            echo "No rows found"
           fi 
         
          
          elif [ "$chos" -eq 2 ]
           then
             read -p "Enter the column name you want to select " col
             read -p "Enter the value you want to select " val 
             num=$(cut -d';' -f1 "$CURRENT_DB/${name}_metadata" | grep -nxF -- "$col" | cut -d':' -f1)
             if [ -z "$num" ]
              then
               echo "Column doesn't exist"
             else
              { echo "$header"; awk -F';' -v pos="$num" -v val="$val" '$pos==val' "$CURRENT_DB/${name}_data"; } | column -t -s';'
             fi             
                         
          else
            echo "Error"
     
        fi         
fi

} 

function delete_from_table(){
       
       local name pkpos kval row lineno conf
 
       read -p "Enter the name of the table " name

        if [ -z "$name" ]
         then
           echo "Empty Name,Please enter an appropriate name"

        elif ! [ -f "$CURRENT_DB/${name}_metadata" ]
         then
           echo "This table $name doesn't exist"
        
         else
            
            pkpos=$(awk -F';' '$3=="pk" {print NR; exit}' "$CURRENT_DB/${name}_metadata")
            read -p "Enter the key value to delete " kval 
            
            if [ -z "$kval" ]
             then
              echo "Empty key value,Please enter an appropriate value"
            else
             row=$(cut -d';' -f"$pkpos" "$CURRENT_DB/${name}_data" | grep -nxF -- "$kval" | head -n1)
             
             if [ -z "$row" ] 
              then
               echo "No such row"

             else
              lineno=${row%%:*}
              read -p "Are you sure?(Y/N) " conf
              if [[ $conf == [Yy] ]]
              then 
                if sed -i "${lineno}d" "$CURRENT_DB/${name}_data" 
                then
                  echo "rows deleted successfully" 
                else 
                  echo "rows couldn't be deleted"
                fi
               else echo "cancelled"
              fi
            fi
            fi
           fi
                              
}

function update_table(){

	local tname pkpos col row kval cidx ctype newval ok tmp
	read -p "Enter the name of the table " tname
	
	if [ -z "$tname" ]
	  then 
	   echo "Empty Name, Enter an appropriate name"
	   
	elif ! [ -f "$CURRENT_DB/${tname}_metadata" ]
         then
           echo "This table $tname doesn't exist"
           
        else
           pkpos=$(awk -F';' '$3=="pk" {print NR;exit}' "$CURRENT_DB/${tname}_metadata")
           read -p "Enter the key value to update " kval 
            
           if [ -z "$kval" ]
            then
             echo "Empty key value,Please enter an appropriate value"
             
           else
             row=$(cut -d';' -f"$pkpos" "$CURRENT_DB/${tname}_data" | grep -nxF -- "$kval" | head -n1)
             
             if [ -z "$row" ] 
              then
               echo "No such row"
            
            else
             read -p "Enter the column name you want to update " col
             cidx=$(cut -d';' -f1 "$CURRENT_DB/${tname}_metadata" | grep -nxF -- "$col" | cut -d':' -f1)
             if [ -z "$cidx" ]
              then
               echo "Column doesn't exist"
             else
               ctype=$(sed -n "${cidx}p" "$CURRENT_DB/${tname}_metadata" | cut -d';' -f2)
               read -p "Enter the new value you want to update the table with " newval
               ok=0
               if [ "$ctype" == int ]
               then 
		if [[ "$newval" =~ ^[0-9]+$ ]]
                then
                       ok=1 
                       
                else
                    echo "Invalid value for $col: it should be only digits" 
                fi

            elif [ "$ctype" == string ]
             then 
                if [[ -z "$newval" || "$newval" == *";"* || "$newval" =~ ^[0-9] ]]
                then 
                    echo "Invalid value for $col: it cannot be empty, contain ;, or start with a digit"
                else
                    ok=1
                    
                fi
	     fi
	     if [ "$ok" -eq 1 ] && [ "$cidx" -eq "$pkpos" ] 
	        then 
	        if cut -d';' -f"$pkpos" "$CURRENT_DB/${tname}_data" | grep -qxF -- "$newval"
	        then
	         echo "key already exists"
	         ok=0
	        fi
	      fi
	      
	     if [ "$ok" -eq 1 ]
	      then
	       tmp=$(mktemp)
	       if awk -F';' -v OFS=';' -v pos="$pkpos" -v key="$kval" -v idx="$cidx" -v new="$newval" '$pos==key {$idx=new} {print}' "$CURRENT_DB/${tname}_data" > "$tmp" && mv "$tmp" "$CURRENT_DB/${tname}_data"
	        then 
	         echo "Row updated successfully"
	         
	        else
	         echo "Update failed"
	         rm -f "$tmp"
	       fi
	     fi
	     
         fi    
             fi
            fi  
        fi
	
}

function show_table_menu(){
        echo "===================================================="
        echo "Table Menu"
        echo "===================================================="
        echo "1)Create Table"
        echo "2)List Tables"
        echo "3)Drop Table"
        echo "4)Insert into Table"
        echo "5)Select from Table"
        echo "6)Delete from Table"
        echo "7)Update Table"
        echo "8)SQL Mode"
        echo "9)Back to Main Menu" 
        echo "----------------------------------------------------"

}

function sql_select(){

	local q table regex header col val num
	q=$1
	shopt -s nocasematch
	regex='^select[[:space:]]+\*[[:space:]]+from[[:space:]]+([A-Za-z_][A-Za-z0-9_]*)([[:space:]]+where[[:space:]]+([A-Za-z_][A-Za-z0-9_]*)[[:space:]]*=[[:space:]]*(.+))?[[:space:]]*$'
	
	if [[ ! $q =~ $regex ]]
	then
	 echo "Syntax error"
	 shopt -u nocasematch
	 return
	fi
	shopt -u nocasematch
	
	table=${BASH_REMATCH[1]}
	col=${BASH_REMATCH[3]}
	val=${BASH_REMATCH[4]}
	val=${val%"${val##*[![:space:]]}"}   
	val=${val#[\'\"]}                    
	val=${val%[\'\"]}      
	
	if [ ! -f "$CURRENT_DB/${table}_metadata" ]
	 then echo "Table doesn't exist"
	 return
	fi
	header=$(cut -d';' -f1 "$CURRENT_DB/${table}_metadata" | paste -sd';')
	if [ -z "$col" ]
	then
	 if [ -s "$CURRENT_DB/${table}_data" ]
	  then { echo "$header"; cat "$CURRENT_DB/${table}_data"; } |column -t -s';'
	 else
	  echo "$header"
	  echo "No rows found"
	 fi
		else
	 num=$(cut -d';' -f1 "$CURRENT_DB/${table}_metadata" | grep -nxF -- "$col" | cut -d':' -f1)
	 if [ -z "$num" ]
	  then echo "Column doesn't exist"
	 else
	  { echo "$header"; awk -F';' -v pos="$num" -v val="$val" '$pos==val' "$CURRENT_DB/${table}_data"; } |column -t -s';'
	 fi
	fi

}

function sql_delete(){

	local q table regex col val num tmp before after
	q=$1
	shopt -s nocasematch
	regex='^delete[[:space:]]+from[[:space:]]+([A-Za-z_][A-Za-z0-9_]*)[[:space:]]+where[[:space:]]+([A-Za-z_][A-Za-z0-9_]*)[[:space:]]*=[[:space:]]*(.+)$'

	if [[ ! $q =~ $regex ]]
	then
	 echo "Syntax error"
	 shopt -u nocasematch
	 return
	fi
	shopt -u nocasematch

	table=${BASH_REMATCH[1]}
	col=${BASH_REMATCH[2]}
	val=${BASH_REMATCH[3]}
	val=${val%"${val##*[![:space:]]}"}
	val=${val#[\'\"]}
	val=${val%[\'\"]}

	
	if [ ! -f "$CURRENT_DB/${table}_metadata" ]
	then
	 echo "Table doesn't exist"
	 return
	fi

	num=$(cut -d';' -f1 "$CURRENT_DB/${table}_metadata" | grep -nxF -- "$col" | cut -d':' -f1)
	if [ -z "$num" ]
	then
	 echo "Column doesn't exist"
	 return
	fi
	
	
	tmp=$(mktemp)
	before=$(wc -l < "$CURRENT_DB/${table}_data")
	if awk -F';' -v pos="$num" -v val="$val" '$pos!=val' "$CURRENT_DB/${table}_data" > "$tmp" && mv "$tmp" "$CURRENT_DB/${table}_data"
	then
	 after=$(wc -l < "$CURRENT_DB/${table}_data")
	 echo "$((before-after)) row(s) deleted"
	else
	 rm -f "$tmp"
	 echo "Delete failed"
	fi	
}
	
	
function sql_mode(){
	local query cmd
	echo "SQL mode. Type exit to go back"
	while true
	do
	  read -rp "sql> " query
	  query=${query%;}
	  if [ -z "$query" ]
	    then
             continue
          elif [[ "$query" == [Ee][Xx][Ii][Tt]  ]]
           then
             break
          else
           cmd=${query%% *}
           cmd=${cmd,,}
           case "$cmd" in
            select)sql_select "$query";;
            delete)sql_delete "$query";;
            *)echo "Syntax error";;
           esac  
          fi
         done

}

function table_menu(){       
        local tans
	while true
		do
        	  show_table_menu
        	  read -p "Choose number from 1 to 9 " tans
        	  case $tans in
	                1)create_table;;
	                2)list_tables;;
	                3)drop_table;;
	                4)insert_into_table;;
                        5)select_from_table;;
                        6)delete_from_table;;
                        7)update_table;;
	                8)sql_mode;;
	                9)break;;
	                *)echo "Invalid! Enter number from 1 to 9";;

                   esac
                  done

}

function connect_databases(){

     local nm
     read -p "Enter the name of Database " nm 
     if [ -z "$nm" ]
        then
           echo "Empty Name,Please enter an appropriate name"
      elif ! [ -d "$DB_ROOT/$nm" ]
        then
           echo "Database $nm doesn't exist" 

      else
           CURRENT_DB="$DB_ROOT/$nm" 
           echo "Connected to $nm"
           table_menu
      fi
}



function drop_database(){

        local n conf
	read -p "Enter the name of Database " n
	if [ -z "$n" ]
	  then
            echo "Empty Name,Please enter an appropriate name"

        elif ! [ -d "$DB_ROOT/$n" ]
        then
           echo "Database $n doesn't exist"
        else
           read -p "Are you sure?(Y/N) " conf
           if [[ $conf == [Yy] ]]
            then 
              if rm -r "$DB_ROOT/$n"
                then
                echo "Database $n dropped successfully"
              else 
                echo "Database cannot be dropped"
              fi
           else 
            echo "Cancelled"
           fi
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
		4) drop_database;;
		5) break;;
		*)echo "Invalid! Enter number from 1 to 5";;

	esac
done
