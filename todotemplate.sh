#!/bin/bash

# =============================
# TODO LIST PROGRAM
#==============================

#Variables 
LIST_DIR="./lists"
LIST=""
TASK=""

# =============================
# Function for displaying help
# =============================

show_help() {
    echo "TODO LIST PROGRAM"
    echo "USAGE: ./todo.sh [OPTIONS]"
    echo ""
    echo "--list NAME        Select a TODO list"
    echo "--add TASK        Add a new task"
    echo "--view        View tasks"
    echo "--complete ID        Mark a task as completed"
    echo "--delete TASK        Delete a task"
    echo "--search KEYWORD        Search tasks"
    echo "--help        Display help"
}

# ============================
# Functions for list management
# ============================

create_list() {
    # TODO: Create a new list file
}

select_list() {
    # TODO: Select an existing list
}

# ==============================
# Functions for task management
# ==============================

add_task() {
    # TODO: Add a task to the selected list
}

view_tasks() {
    # TODO: Display the tasks
}

delete_task() {
    # TODO: Delete a task
}

complete_task() {
    # TODO: Marks a task as completed
}

update_task() {
    # TODO: Update an existing task
}

# =============================
# Function for searching
# =============================

search_tasks() {
    # TODO: Search tasks by ketword or tag
}

# ===============================
# Functions for argument parsing
# ===============================

parse_arguments() {

    while [[ $# -gt 0 ]]
    do

        case "$1" in

            --list)
                # TODO: Reads list name
                shift
                ;;

            --add)
                # TODO: Reads task description
                shift
                ;;

            --view)
                #TODO: Set view option
                shift
                ;;

            --delete)
                # TODO: Read task ID
                shift
                ;;

            --complete)
                # TODO: Read task ID
                shift
                ;;

            --search)
                # TODO: Read search keyword
                shift
                ;;

            --help)
                show_help
                exit 0
                ;;

            *)
                echo "Error: Unknown option $1"
                exit 1
                ;;

        esac

    done
}

# ==================
# The main program
# ==================

main() {
    # TODO: Initialise program

    # TODO: Parse command-line arguments

    # TODO: Execute requested operation
}

main "$@"
