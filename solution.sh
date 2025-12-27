#!/bin/bash

# ---------------- FILES ----------------
USER_FILE="user.txt"
EMP_FILE="employee.txt"
LOG_FILE="ems.log"

# ---------------- USAGE ----------------
usage() {
    echo "Usage: $0 {1|2|3|4}"
    echo "1 - Insert Employee"
    echo "2 - Delete Employee"
    echo "3 - Update Employee"
    echo "4 - Print Employee by Department"
}

# ---------------- FILE CHECK ----------------
check_files() {
    if [ ! -f "$USER_FILE" ]
    then
        echo "user.txt not found"
        exit 2
    fi

    if [ ! -f "$EMP_FILE" ]
    then
        touch "$EMP_FILE"
    fi

    if [ ! -w "$EMP_FILE" ]
    then
        echo "No write permission on employee.txt"
        exit 3
    fi
}

# ---------------- LOGGING ----------------
log_action() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') : $1" >> "$LOG_FILE"
}

# ---------------- LOGIN ----------------
login() {
    echo "Enter User ID:"
    read uid
    echo "Enter Password:"
    read pwd

    if grep -q "^$uid#$pwd$" "$USER_FILE"
    then
        echo "Login successful"
        if echo "$uid" | grep -q "^admin"
        then
            ROLE="ADMIN"
        else
            ROLE="USER"
        fi
        log_action "Login success for user $uid"
    else
        echo "Invalid login"
        log_action "Failed login attempt for user $uid"
        exit 6
    fi
}

# ---------------- VALIDATIONS ----------------
validate_name() {
    if echo "$1" | grep -q "^[A-Za-z]\+$"
    then
        return 0
    else
        echo "Invalid Name"
        return 1
    fi
}

validate_dept() {
    if echo "$1" | grep -q "^[A-Z]\{3\}$"
    then
        return 0
    else
        echo "Invalid Dept"
        return 1
    fi
}

validate_mobile() {
    if echo "$1" | grep -q "^[0-9]\{10\}$"
    then
        return 0
    else
        echo "Invalid Mobile"
        return 1
    fi
}

validate_salary() {
    if echo "$1" | grep -q "^[0-9]\+$"
    then
        return 0
    else
        echo "Invalid Salary"
        return 1
    fi
}

# ---------------- INSERT ----------------
insert_emp() {
    echo "Enter Emp ID:"
    read id

    if grep -q "^$id:" "$EMP_FILE"
    then
        echo "Employee already exists"
        return
    fi

    echo "Enter Name:"
    read name
    validate_name "$name" || return

    echo "Enter Designation:"
    read desig

    echo "Enter Salary:"
    read sal
    validate_salary "$sal" || return

    echo "Enter Dept:"
    read dept
    validate_dept "$dept" || return

    echo "Enter Mobile:"
    read mob
    validate_mobile "$mob" || return

    echo "$id:$name:$desig:$sal:$dept:$mob" >> "$EMP_FILE"
    sort "$EMP_FILE" -o "$EMP_FILE"

    log_action "Inserted employee ID $id"
    echo "Employee inserted"
}

# ---------------- DELETE ----------------
delete_emp() {
    echo "Enter Emp ID:"
    read id

    if ! grep -q "^$id:" "$EMP_FILE"
    then
        echo "Employee not found"
        return
    fi

    grep -v "^$id:" "$EMP_FILE" > temp.txt
    mv temp.txt "$EMP_FILE"

    log_action "Deleted employee ID $id"
    echo "Employee deleted"
}

# ---------------- UPDATE ----------------
update_emp() {
    echo "Enter Emp ID:"
    read id

    if ! grep -q "^$id:" "$EMP_FILE"
    then
        echo "Employee not found"
        return
    fi

    grep -v "^$id:" "$EMP_FILE" > temp.txt

    echo "Enter New Name:"
    read name
    validate_name "$name" || return

    echo "Enter New Designation:"
    read desig

    echo "Enter New Salary:"
    read sal
    validate_salary "$sal" || return

    echo "Enter New Dept:"
    read dept
    validate_dept "$dept" || return

    echo "Enter New Mobile:"
    read mob
    validate_mobile "$mob" || return

    echo "$id:$name:$desig:$sal:$dept:$mob" >> temp.txt
    sort temp.txt > "$EMP_FILE"
    rm temp.txt

    log_action "Updated employee ID $id"
    echo "Employee updated"
}

# ---------------- PRINT BY DEPT ----------------
print_by_dept() {
    echo "Enter Dept:"
    read dept
    validate_dept "$dept" || return

    grep ":$dept:" "$EMP_FILE"
}

# ---------------- MENU ----------------
menu() {
    local choice=$1

    if [ "$ROLE" = "USER" ] && [ "$choice" -ne 4 ]
    then
        echo "Read-only access"
        return
    fi

    case $choice in
    1) insert_emp ;;
    2) delete_emp ;;
    3) update_emp ;;
    4) print_by_dept ;;
    *) echo "Invalid choice" ;;
    esac
}

# ---------------- MAIN ----------------
if [ $# -ne 1 ]
then
    usage
    exit 1
fi

check_files
login
menu "$1"
