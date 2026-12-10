#!/bin/bash

# Variables
choice=0
task=""

# Functions

add_task() {
    echo "Enter task to add:"
    read task

    # TODO: Add task
}

view_tasks() {
    echo "Displaying tasks..."

    # TODO: Display all tasks
}

remove_task() {
    echo "Enter task number to remove:"
    read task

    # TODO: Remove selected task
}

# Main program

while [ "$choice" != 4 ]
do
    echo ""
    echo "========== TODO LIST =========="
    echo "1. Add Task"
    echo "2. View Tasks"
    echo "3. Remove Task"
    echo "4. Exit"
    echo "==============================="

    echo -n "Enter choice: "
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
            echo "Goodbye!"
            ;;

        *)
            echo "Invalid choice! Try again."
            ;;

    esac

done
