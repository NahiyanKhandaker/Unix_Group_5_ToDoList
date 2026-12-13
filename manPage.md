# NAME
`todo.sh` - a command line To-Do list manager program by team 5 (scroll down for authors near end)

## SYNOPSIS (How to type out command)
```
todo.sh --create NAME
todo.sh --list NAME ACTION [OPTIONS]
todo.sh --help
```

## DESCRIPTION
- Manages several to-do lists, each one is its own text file
- Every task has an ID, title, due date, priority, tags, status & repeat type
- New tasks start as "incomplete", default priority is medium
- Unfinished tasks past their due date show "(OVERDUE)" when viewed
- A welcome banner prints every time it runs
- No configuration files are required

## OPTIONS

#### List Options:
- `create NAME` makes a new list (letters, numbers, -, and _ only)
- `--list NAME` picks which list to use (needed for every action except --create and --help)

#### ACTIONS (pick one):
- `--add "TEXT"` adds a task
- `--view` shows all tasks, add `priority LEVEL` or `--tag TAG` to filter
- `--complete ID` marks a task done. If it repeats, the next copy is added with the next due date
- `--delete ID` deletes a task, then the rest get renumbered
- `--modify ID` changes a task, used with `--title`, `--due`, `--priority` or `--tag`
- `--search WORD` finds tasks where the title or tags match (not case sensitive)
- `--sort due` or `--sort priority` shows tasks in order (priority goes high, medium, low)

####  EXTRA OPTIONS
- `--title TEXT` new title (with --modify)
- `--due YYYY-MM-DD` due date
- `--priority high|medium|low`
- `--tag TAGS` comma seperated, e.g. work,urgent
- `--repeat daily|weekly|monthly` (only works with --add)
- `--help` shows the help screen

#### FILES
- `./lists/` folder, made automatically, inside the folder you run the script from
- `./lists/NAME.txt` one file per list
- Each line is one task: `ID|title|due|priority|tags|status|repeat
- So task text can't contain |

#### EXIT STATUS
  - `0` = worked
  - `1` = error (unknown option, missing values, bad date/priority, list or task ID doesn't exist, empty list)

#### EXAMPLES (one per feature)
- `./todo.sh --create work`
- `./todo.sh --list work --add "Finish report" --due 2026-12-20 --priority high --tag work,uni`
- `./todo.sh --list work --add "Gym" --due 2026-12-14 --repeat weekly`
- `./todo.sh --list work --view --priority high`
- `./todo.sh --list work --modify 1 --due 2026-12-22`
- `./todo.sh --list work --complete 2`
- `./todo.sh --list work --delete 1`
- `./todo.sh --list work --search report`
- `./todo.sh --list work --sort due`

#### AUTHORS
- Nahiyan Khandaker
- Oliver Donaldson
- Wisdom Odukudu
- Ronal Ryan
- Reuben Clarke
- Luca Josh



