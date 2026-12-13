### 1. Briefly explain what our TODO List Manager does
### 2. Show the help menu - Run `./todo.sh --help` to demonstrate available commands
### 3. Create a list called university using `./todo.sh --create university`
### 4. Run ls lists/ to show that your list has been saved
### 5. Add 2-3 tasks with different titles priorities, due dates & tags. example:
                      ```
                      ./todo.sh --list university --add "name" --priority high --due 2026-10-15
                      ./todo.sh --list university --add "name2" --due 2026-12-20 --tag programming
                      ./todo.sh --list university --add "name3" --priority high --repeat weekly --due 2026-12-15
                      ```
### 6. Display all tasks using `./todo.sh --list university --view`
### 7. Filter tasks by using `./todo.sh --list university --view --priority high`
### 8. Change an existing tasks priority/due date using `./todo.sh --list university --modify 1 --priority low`
### 9. Complete a task by using `./todo.sh --list university --complete 3`
### 10. Delete a task with `./todo.sh --list university --delete 3`
### 11. Display the list after updates with command from step 6
### 12. Purposely show invalid argument handling by using stuff like `--priority extreme`, after adding a task or `--due tomorrow` or even `--complete 999`
### 13. Show how the tasks are stored by using `cat lists/university.txt`
### 14. Test out searching feature by writing `./todo.sh --list university --search programming`
### 15. Sort tasks by due date by implementing `./todo.sh --list university --sort due`
### 16. Also show that the sorting is working accordingly with `./todo.sh --list university --sort priority`
