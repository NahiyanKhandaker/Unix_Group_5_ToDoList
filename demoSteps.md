# Demo Video Flow

### 1. Intro
Briefly explain what our TODO List Manager does.

### 2. Help menu
Show the help menu to demonstrate the available commands:
```
./todo.sh --help
```

### 3. Create a list
Create a list called university:
```
./todo.sh --create university
```

### 4. Show the list was saved
```
ls lists/
```

### 5. Add tasks
Add 2-3 tasks with different titles, priorities, due dates & tags. Example:
```
./todo.sh --list university --add "name" --priority high --due 2026-10-15
./todo.sh --list university --add "name2" --due 2026-12-20 --tag programming
./todo.sh --list university --add "name3" --priority high --repeat weekly --due 2026-12-15
```

### 6. View all tasks
```
./todo.sh --list university --view
```

### 7. Filter tasks
```
./todo.sh --list university --view --priority high
```

### 8. Modify a task
Change an existing task's priority/due date:
```
./todo.sh --list university --modify 1 --priority low
```

### 9. Complete a task
```
./todo.sh --list university --complete 3
```

### 10. Delete a task
```
./todo.sh --list university --delete 3
```

### 11. View the list after updates
```
./todo.sh --list university --view
```

### 12. Show error handling
Purposely use invalid arguments, e.g. after adding a task:
```
./todo.sh --list university --add "test" --priority extreme
./todo.sh --list university --add "test" --due tomorrow
./todo.sh --list university --complete 999
```

### 13. Show how tasks are stored
```
cat lists/university.txt
```

### 14. Search
```
./todo.sh --list university --search programming
```

### 15. Sort by due date
```
./todo.sh --list university --sort due
```

### 16. Sort by priority
```
./todo.sh --list university --sort priority
```
