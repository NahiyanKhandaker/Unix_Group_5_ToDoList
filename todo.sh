#!/bin/bash

# Array to store tasks
declare -a tasks=()

# Display menu
display_menu() {
    echo "======================"
    echo "       TODO LIST      "
    echo "======================"
    echo "1. Add task"
    echo "2. View tasks"
    echo "3. Remove task"
    echo "4. Exit"
    echo "======================"
}

# Add a task
add_task() {
    echo "Enter task:"
    read task

    # TODO: Add task to array

}

# View all tasks
view_tasks() {
    echo "Your Tasks:"

    # TODO: Loop through array and display tasks

}

# Remove a task
remove_task() {
    echo "Enter task number to remove:"
    read task_num

    # TODO: Remove selected task

}

# Main program loop
while true
do
    display_menu

    echo "Choose an option:"
    read choice

    case $choice in
        1)
            add_task
            ;;
        2)
            view_tasks
            ;;
        3)
            remove_task
            ;;
        4)
            echo "Exiting TODO List..."
            exit 0
            ;;
        *)
            echo "Invalid option!"
            ;;
    esac

done
