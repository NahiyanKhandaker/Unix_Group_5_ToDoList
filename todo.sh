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

# Optional Task properties
DUE_DATE=""
PRIORITY=""
TAGS=""
RECURRENCE="none"
SORT=""

# =============================
# Function for displaying help
# =============================

show_help() {
    echo "========================================"
    echo "TODO LIST MANAGER"
    echo "========================================"
    echo ""
    echo "How to use: ./todo.sh --list NAME [ACTION] [OPTIONS]"
    echo ""
    echo "List Management:"
    echo "    --list NAME         Select a TODO list"
    echo "    --create NAME       Create a new TODO list"
    echo ""
    echo "Task Management:"
    echo "    --add TASK          Add a new task"
    echo "    --complete ID       Mark a task as completed"
    echo "    --delete ID         Delete a task"
    echo "    --modify ID         Modify an existing task"
    echo ""
    echo "Task Options:"
    echo "    --title TEXT        Set/Change an existing task title"
    echo "    --due Date          Set task due date (YYYY-MM-DD)"
    echo "    --priority LEVEL    Set priority (high/medium/low)"
    echo "    --tag TAGS          Set comma-separated tags"
    echo "    --repeat TYPE       Set recurrence (daily/weekly/monthly)"
    echo ""
    echo "Display:"
    echo "    --view              View tasks"
    echo "    --search KEYWORD    Search tasks"
    echo "    --sort FIELD        Sort by due or priority"
    echo ""
    echo "General:"
    echo "    --help              Display this help message"
    echo ""
    echo "========================================"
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

    # Check list name was provided
    if [[ -z "$LIST" ]]; then
        echo "Error: Please provide list name"
        return 1
    fi

    #Only allow letters, numbers underscores and hyphens
    if [[ ! "$LIST" =~ ^[a-zA-Z0-9_-]+$ ]]; then
        echo "Error: List names must only contain Numbers, Letters, - and _"
        return 1
    fi

    #Check if list already exists
    if [[ -f "$LIST_DIR/$LIST.txt" ]]; then
        echo "Error: A list named '$LIST' already exists"
        return 1
    fi

    #Create new list file
    if touch "$LIST_DIR/$LIST.txt"; then
        echo "TODO list '$LIST' created successfully"
    else
        echo "Error: List could not be created"
        return 1
    fi
}

select_list() {

    if [[ ! -f "$LIST_DIR/$LIST.txt" ]]; then
        echo "Error: List '$LIST' does not exist."
        exit 1
    fi

    #Store the path of the selected TODO list
    LIST_FILE="$LIST_DIR/$LIST.txt"
}

# ==============================
# Functions for task management
# ==============================

add_task() {
    
    # Check that the task description isn't empty
    if [[ -z "$TASK" ]]; then
        echo "Error: Task description must not be empty"
        return 1
    fi

    # Prevent pipes from disrupting file format
    if [[ "$TASK" == *"|"* || "$DUE_DATE" == *"|"* || "$PRIORITY" == *"|"* || "$TAGS" == *"|"* || "$RECURRENCE" == *"|"* ]]; then
        echo "Error: Task details cannot contain |."
        return 1
    fi

    # Validate the priority
    if [[ -n "$PRIORITY" && ! "$PRIORITY" =~ ^(high|medium|low)$ ]]; then
        echo "Error: Priority must be high, medium or low"
        return 1
    fi

    # Validate due date
    if [[ -n "$DUE_DATE" && ! "$DUE_DATE" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
        echo "Error: Date must use format YYYY-MM-DD"
        return 1
    fi

    # Validate Recurrence
    if [[ ! "$RECURRENCE" =~ ^(none|daily|weekly|monthly)$ ]]; then
        echo "Error: Invalid recurrence type"
        return 1
    fi

    # Set default priority
    local task_priority="medium"
    if [[ -n "$PRIORITY" ]]; then
        task_priority="$PRIORITY"
    fi

    # Generate next task ID based on existing IDs
    # Counts non-empty lines and adds 1 to get the next ID
    local task_id
    task_id=$(awk 'NF {count++} END {print count+1}' "$LIST_FILE")

    # New tasks default to incomplete
    local status="incomplete"

    # Save new task
    if printf '%s|%s|%s|%s|%s|%s|%s\n' \
        "$task_id" "$TASK" "$DUE_DATE" "$task_priority" \
        "$TAGS" "$status" "$RECURRENCE" >> "$LIST_FILE"; then

        echo "Task added successfully"
        echo "Task ID: $task_id"
        echo "Description: $TASK"

    else
        echo "Error: Task could not be saved"
        return 1
    fi
}

view_tasks() {

    # Check if list contains tasks
    if [[ ! -s "$LIST_FILE" ]]; then
        echo "This TODO list is empty"
        return 1
    fi

    echo "========================================"
    echo "TODO list: $LIST"
    echo "========================================"

    # Read and display each task
    # Splits each line on | into separate fields
    while IFS='|' read -r id title due priority tags status recurrence; do

        # Skip empty lines
        [[ -z "$id" ]] && continue

        # Filters to skip tasks that don't match --priority or --tag if given
        [[ -n "$PRIORITY" && "$priority" != "$PRIORITY" ]] && continue
        [[ -n "$TAGS" && ",$tags," != *",$TAGS,"* ]] && continue

        # Mark tasks whose due date has passed and ones that arent completed yet
        if [[ "$status" != "complete" ]] && is_overdue "$due"; then
            due="$due (OVERDUE)"
        fi

        # Display optional fields as N/A when empty
        due="${due:-N/A}"
        priority="${priority:-N/A}"
        tags="${tags:-N/A}"
        recurrence="${recurrence:-N/A}"

        echo ""
        echo "ID:          $id"
        echo "Task:        $title"
        echo "Due Date:    $due"
        echo "Priority:    $priority"
        echo "Tags:        $tags"
        echo "Status:      $status"
        echo "Recurrence:  $recurrence"
        echo "----------------------------------------"

    done < "${1:-$LIST_FILE}"
}

delete_task() {

    if [[ -z "$TASK_ID" || ! "$TASK_ID" =~ ^[0-9]+$ ]]; then
        echo "Error: Please provide a task ID"
        return 1
    fi

    # Create a temporary file
    # Write changes to the temp file first, then replace the original 
    # So the list isn't damaged if something fails
    local temp_file
    temp_file=$(mktemp "${LIST_FILE}.XXXXXX") || {
        echo "Error: Could not create temporary list"
        return 1
    }

    local found=0
    local new_id=0
    local id title due priority tags status recurrence

    # Read every task from original list
    # Splits each line on | into separate fields
    # The || part makes sure the last line is read even if it has no newline
    while IFS='|' read -r id title due priority tags status recurrence || [[ -n "$id" ]]; do

        # Skip empty lines
        [[ -z "$id" ]] && continue

        # Skip the task that should be deleted
        if [[ "$id" == "$TASK_ID" ]]; then
            found=1
            continue
        fi

        # Give the remaining task its new sequential ID
        ((new_id++))

        # Write the task to temp file
        printf '%s|%s|%s|%s|%s|%s|%s\n' \
            "$new_id" "$title" "$due" "$priority" \
            "$tags" "$status" "$recurrence" >> "$temp_file"

    done < "$LIST_FILE"

    # Check whether requested task existed
    if [[ "$found" -eq 0 ]]; then
        rm -f "$temp_file"
        echo "Error: Task ID $TASK_ID does not exist"
        return 1
    fi

    # Replace original list with updated file
    if mv "$temp_file" "$LIST_FILE"; then
        echo "Task $TASK_ID deleted successfully"
        echo "Remaining tasks have been renumbered"
    else
        rm -f "$temp_file"
        echo "Error: Could not update TODO list"
        return 1
    fi
}

complete_task() {

    # Check that a valid ID is provided
    if [[ -z "$TASK_ID" || ! "$TASK_ID" =~ ^[0-9]+$ ]]; then
        echo "Error: Please provide task ID"
        return 1
    fi

    # Create a temporary file
    # Write changes to the temp file first, then replace the original 
    # So the list isn't damaged if something fails
    local temp_file
    temp_file=$(mktemp "${LIST_FILE}.XXXXXX") || {
        echo "Error: Could not create temporary file"
        return 1
        
    }

    local found=0
    local id title due priority tags status recurrence
    local new_task=""

    # Read every task from original list
    # Splits each line on | into separate fields
    # The || part makes sure the last line is read even if it has no newline
    while IFS='|' read -r id title due priority tags status recurrence || [[ -n "$id" ]]; do

        [[ -z "$id" ]] && continue

        # Find the requested task
        if [[ "$id" == "$TASK_ID" ]]; then
            found=1

            # Check whether it is already complete
            if [[ "$status" == "complete" ]]; then
                rm -f "$temp_file"
                echo "Task $TASK_ID is already complete"
                return 0
            fi

            # Update its status
            status="complete"
            
            # If it repeats, use next_due_date to build the next copy
            if [[ "$recurrence" != "none" && -n "$due" ]]; then
                local new_due
                new_due=$(next_due_date "$due" "$recurrence")
                new_task="$title|$new_due|$priority|$tags|incomplete|$recurrence"
            fi
        fi

        # Write the task, preserving all other info
        printf '%s|%s|%s|%s|%s|%s|%s\n' \
            "$id" "$title" "$due" "$priority" \
            "$tags" "$status" "$recurrence" >> "$temp_file"

    done < "$LIST_FILE"

    # Check whether task existed
    if [[ "$found" -eq 0 ]]; then
        rm -f "$temp_file"
        echo "Error: Task ID $TASK_ID does not exist"
        return 1
    fi

    # Replace the original list
    if mv "$temp_file" "$LIST_FILE"; then
        echo "Task $TASK_ID marked as complete"

        # If the task repeats, add the next copy with a new ID
        if [[ -n "$new_task" ]]; then
            local next_id
            next_id=$(awk 'NF {count++} END {print count+1}' "$LIST_FILE")
            echo "$next_id|$new_task" >> "$LIST_FILE"
            echo "Next repeat added as task $next_id"
        fi
    else
        rm -f "$temp_file"
        echo "Error: Could not update the TODO list"
        return 1
    fi
}

modify_task() {

    # Check that a valid task ID was provided
    if [[ -z "$TASK_ID" || ! "$TASK_ID" =~ ^[0-9]+$ ]]; then
        echo "Error: Please provide a valid ID"
        return 1
    fi

    #Check at least one field was given
    if [[ -z "$TASK" && -z "$DUE_DATE" && -z "$PRIORITY" && -z "$TAGS" ]]; then
        echo "Error: Please provide at least one field"
        return 1
    fi

    #Prevent pipes from disrupting the file format
    if [[ "$TASK" == *"|"* || "$DUE_DATE" == *"|"* || "$PRIORITY" == *"|"* || "$TAGS" == *"|"* ]]; then
        echo "Error: Task details cannot contain |."
        return 1
    fi

    # Validate priority
    if [[ -n "$PRIORITY" && ! "$PRIORITY" =~ ^(high|medium|low)$ ]]; then
        echo "Error: Priority must be high, medium or low"
        return 1
    fi

    # Validate due date format
    if [[ -n "$DUE_DATE" && ! "$DUE_DATE" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
        echo "Error: Date must use format YYYY-MM-DD"
        return 1
    fi

    # Create a temporary file
    # Write changes to the temp file first, then replace the original 
    # So the list isn't damaged if something fails
    local temp_file
    temp_file=$(mktemp "${LIST_FILE}.XXXXXX") || {
        echo "Error: Could not create temporary file"
        return 1
    }

    local found=0
    local id title due priority tags status recurrence

    # Read every task from original list
    # Splits each line on | into separate fields
    # The || part makes sure the last line is read even if it has no newline
    while IFS='|' read -r id title due priority tags status recurrence || [[ -n "$id" ]]; do

        [[ -z "$id" ]] && continue

        # Find the requested task
        if [[ "$id" == "$TASK_ID" ]]; then
            found=1

            # Update only the fields that were provided
            [[ -n "$TASK" ]] && title="$TASK"
            [[ -n "$DUE_DATE" ]] && due="$DUE_DATE"
            [[ -n "$PRIORITY" ]] && priority="$PRIORITY"
            [[ -n "$TAGS" ]] && tags="$TAGS"
        fi

        # Save the task, preserving all other information
        printf '%s|%s|%s|%s|%s|%s|%s\n' \
            "$id" "$title" "$due" "$priority" \
            "$tags" "$status" "$recurrence" >> "$temp_file"

    done < "$LIST_FILE"

    # Check whether the task existed
    if [[ "$found" -eq 0 ]]; then
        rm -f "$temp_file"
        echo "Error: Task ID $TASK_ID does not exist"
        return 1
    fi

    # Replace the original list
    if mv "$temp_file" "$LIST_FILE"; then
        echo "Task $TASK_ID modified successfully"
    else
        rm -f "$temp_file"
        echo "Error: Could not update the TODO list"
        return 1
    fi
}
# ==============================
# Functions for date handling
# ==============================

# YYYY-MM-DD dates can be compared like text 

is_overdue(){
    local due="$1"
    [[ -z "$due" ]] && return 1 #empty due dates cant be overdue
    local today
    today=$(date +%Y-%m-%d)
    #returns 1 if its not due and 0 if it is
    if [[ "$due" < "$today" ]]; then
        return 0
    fi
    return 1
}

# prints the next due date  for recurring task if theres none returns 1
next_due_date(){
    local due="$1"
    local recurrence="$2"
    
    case "$recurrence" in 
    daily)
        echo "$(date -d "$due +1 day" +%Y-%m-%d)"
        return 0
        ;;
    weekly)
        echo "$(date -d "$due +1 week" +%Y-%m-%d)"
        return 0
        ;;
    monthly) # Monthly uses date's rollover (31st jan gives early March instead of 28/29 of feb).
        echo "$(date -d "$due +1 month" +%Y-%m-%d)"
        return 0
        ;;
    *)
        return 1
        ;;
    esac
}

# =============================
# Function for sorting tasks
# =============================

sort_tasks() {

    # Check list contains tasks
    if [[ ! -s "$LIST_FILE" ]]; then
        echo "This TODO list is empty"
        return 1
    fi

    # Sort based on selected field
    # Sorted lines are passed to view_tasks so they show in the same format 
    # And use the same filters
    case "$SORT" in

        # Sort by the 3rd field by due date
        due)
            view_tasks <(sort -t '|' -k3,3 "$LIST_FILE")
            ;;

        # puts 1/2/3 in front so high/medium/low sort in order, then cuts it off
        priority)
            view_tasks <(awk -F'|' '
                $4 == "high"   { print "1|" $0 }
                $4 == "medium" { print "2|" $0 }
                $4 == "low"    { print "3|" $0 }
            ' "$LIST_FILE" | sort -t '|' -k1,1n | cut -d'|' -f2-)
            ;;

        *)
            echo "Error: Sort must be due or priority"
            return 1 
            ;;
    esac
}

# =============================
# Function for searching
# =============================

search_tasks() {

    # Check that a keyword was provided
    if [[ -z "$KEYWORD" ]]; then
        echo "Error: Please provide a search keyword"
        return 1
    fi

    echo "Search results for: $KEYWORD"

    # Search through task titles and tags
    # Case-insensitive matches on the title's 2nd field or tags 5th field
    local found

    found=$(awk -F'|' -v keyword="$KEYWORD" '
        tolower($2) ~ tolower(keyword) || tolower($5) ~ tolower(keyword) ' "$LIST_FILE")

    # Check for results
    if [[ -z "$found" ]]; then
        echo "No matching tasks found"
        return 1
    fi

    # Pass the matching tasks to view_tasks so they show in same format
    view_tasks <(echo "$found")
}

# ===============================
# Functions for argument parsing
# ===============================

# Loop through every argument user types
# Each option takes the next word as its value, then shift 2 moves past both
# If the value is missing or is another option (--something), show an error

parse_arguments() {

    while [[ $# -gt 0 ]]
    do

        case "$1" in

            --list)
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error: Missing list name."
                    exit 1
                fi

                LIST="$2"
                shift 2
                ;;

            --add)
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error: Missing task description"
                    exit 1
                fi

                ACTION="add"
                TASK="$2"
                shift 2
                ;;

            --view)
                ACTION="view"
                shift
                ;;

            --delete)
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error: Missing task ID."
                    exit 1
                fi

                ACTION="delete"
                TASK_ID="$2"
                shift 2
                ;;

            --complete)
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error: Missing task ID."
                    exit 1
                fi

                ACTION="complete"
                TASK_ID="$2"
                shift 2
                ;;

            --modify)
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error: Missing task ID."
                    exit 1
                fi

                ACTION="modify"
                TASK_ID="$2"
                shift 2
                ;;

            --search)
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error: Missing search keyword"
                    exit 1
                fi

                ACTION="search"
                KEYWORD="$2"
                shift 2
                ;;

            --title)
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error: Missing task title"
                    exit 1
                fi

                TASK="$2"
                shift 2
                ;;
                
            --due)
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error: Missing due date."
                    exit 1
                fi

                DUE_DATE="$2"
                shift 2
                ;;

            --priority)
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error: Missing priority."
                    exit 1
                fi

                PRIORITY="$2"
                shift 2
                ;;

            --tag)
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error: Missing tags."
                    exit 1
                fi

                TAGS="$2"
                shift 2
                ;;

            --repeat)
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error: Missing recurrence type."
                    exit 1
                fi

                RECURRENCE="$2"
                shift 2
                ;;

            --sort)
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error: Missing sorting field."
                    exit 1
                fi

                SORT="$2"
                ACTION="sort"
                shift 2
                ;;

            --help)
                show_help
                exit 0
                ;;

            --create)
                if [[ -z "$2" || "$2" == --* ]]; then
                    echo "Error: Missing list name."
                    exit 1
                fi

                LIST="$2"
                ACTION="create"
                shift 2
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

    initialise

    welcome

    # Read the options the user provided and store em into variables

    parse_arguments "$@"

    # Check whether an action was provided
    if [[ -z "$ACTION" ]]; then
        echo "Error: No action specified"
        show_help
        exit 1
    fi

    # Handle list creation separately because the list does not need to exist yet
    if [[ "$ACTION" == "create" ]]; then
        create_list
        exit $?
    fi

    # Check whether a list was selected
    if [[ -z "$LIST" ]]; then
        echo "Error: Please select a TODO list using --list"
        exit 1
    fi

    # Validate selected list
    select_list

    # Runs the function that matches chosen action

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

        modify)
            modify_task
            ;;

        search)
            search_tasks
            ;;

        sort)
            sort_tasks
            ;;

        create)
            create_list
            ;;
    esac
}

main "$@"
