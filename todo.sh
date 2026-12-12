#!/bin/bash

# =============================
# TODO LIST PROGRAM
#==============================

#Variables 
LIST_DIR="./lists"
LIST=""
TASK=""
ACTION=""
TASK_ID=""
KEYWORD=""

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
    echo "--delete ID        Delete a task"
    echo "--update ID        Update an existing task"
    echo "--search KEYWORD        Search tasks"
    echo "--help        Display help"
}

# ============================
# initialisation
# ============================

initialise() {
    # Create lists directory if it doesn't exist
    if [[ ! -d "$LIST_DIR" ]]; then
        mkdir -p "$LIST_DIR"
    fi
}

# ============================
# Functions for list management
# ============================

create_list() {
    # TODO: Create a new list file
}

select_list() {
    # TODO: Select an existing list
    if [[ ! -f "$LIST_DIR/$LIST" ]]; then
        echo "Error: List '$LIST' does not exist."
        exit 1
    fi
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
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error: Missing list name."
                    exit 1
                fi

                LIST="$2"
                shift 2
                ;;

            --add)
                # TODO: Reads task description
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error: Missing task description"
                    exit 1
                fi

                ACTION="add"
                TASK="$2"
                shift 2
                ;;

            --view)
                #TODO: Set view option
                ACTION="view"
                shift
                ;;

            --delete)
                # TODO: Read task ID
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error: Missing task ID."
                    exit 1
                fi

                ACTION="delete"
                TASK_ID="$2"
                shift 2
                ;;

            --complete)
                # TODO: Read task ID
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error:Missing task ID."
                    exit 1
                fi

                ACTION="complete"
                TASK_ID="$2"
                shift 2
                ;;

            --update)
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error: Missing task ID."
                    exit 1
                fi

                ACTION="update"
                TASK_ID="$2"
                shift 2
                ;;

            --search)
                # TODO: Read search keyword
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error: Missing search keyword"
                    exit 1
                fi

                ACTION="search"
                KEYWORD="$2"
                shift 2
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
# Welcome screen
# ==================

welcome() {

    echo "========================================"
    echo "TODO LIST MANAGER"
    echo "========================================"
    echo ""
    echo "Welcome to your personal task manager"
    echo ""
    echo "Organise your tasks and track progress"
    echo ""
    echo "----------------------------------------"
    echo ""
    echo "Use ./todo.sh --help to view commands."
    echo ""
    echo "========================================"
    echo ""

}

# ==================
# The main program
# ==================

main() {
    # TODO: Initialise program
    initialise

    # TODO: Parse command-line arguments
    parse_arguments "$@"

    # Check whether an action was provided
    if [[ -z "$ACTION" ]]; then
        echo "Error: No action specified"
        show_help
        exit 1
    fi

    # Check whether a list was selected
    if [[ -z "$LIST" ]]; then
        echo "Error: pPlease select a TODO list using --list."
        exit 1
    fi

    #v Validate selected list
    select_list

    # TODO: Execute requested operation
    case "$ACTION" in

        add)
            add_task
            ;;

        view)
            view_tasks
            ;;

        delete)
            delete_task
            ;;

        complete)
            complete_task
            ;;

        update)
            update_task
            ;;

        search)
            search_tasks
            ;;
    esac
}

main "$@"
