# SPEC.md — Team Contract

**Read this before writing any code.** Any change to this file must be agreed in the group chat first.

## 1. Storage format

- Each list is a file: `lists/<listname>.txt`
- One task per line, pipe-delimited. No pipes allowed inside fields.

**Format:**

`ID|Title|DueDate|Priority|Tags|Status|Recurrence`

**Example `lists/work.txt`:**

    1|Finish report|2026-12-15|high|work,presentation|incomplete|none
    2|Buy groceries|2026-12-18|medium|personal,shopping|incomplete|weekly

**Field rules:**
- `ID` — integer, unique within the list, never reused.
- `Title` — free text, no `|`.
- `DueDate` — `YYYY-MM-DD` or empty if none.
- `Priority` — `high` | `medium` | `low`.
- `Tags` — comma-separated, no spaces, or empty.
- `Status` — `incomplete` | `complete`.
- `Recurrence` — `none` | `daily` | `weekly` | `monthly`.

## 2. Commands (agreed interface)

```bash
./todo.sh --list <name> --add "Title" [--due YYYY-MM-DD] [--priority high|medium|low] [--tag tag1,tag2] [--repeat daily|weekly|monthly]

./todo.sh --list <name> --modify <id> [--due YYYY-MM-DD] [--priority high|medium|low] [--tag tag1,tag2]

./todo.sh --list <name> --delete <id>

./todo.sh --list <name> --complete <id>

./todo.sh --list <name> --view [--priority high|medium|low] [--tag tag] [--sort due|priority]

./todo.sh --list <name> --search "keyword"

./todo.sh --help
```
## 3. Recurring tasks

- Completing a recurring task automatically creates its next occurrence.
- The new task retains the original title, priority, tags and recurrence.
- The next due date is calculated from the previous due date:
  - `daily` — +1 day.
  - `weekly` — +7 days.
  - `monthly` — +1 month.
- The original task is marked as `complete`.
- The new task receives a new, unique ID.
- Tasks with `none` recurrence do not generate new tasks.
