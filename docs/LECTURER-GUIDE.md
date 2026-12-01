# Lecturer guide -- Classroom JupyterHub

*Classroom JupyterHub packaged by Robert Bakyayita*

As a lecturer you can do everything students can, plus:

| Folder | What you can do |
|---|---|
| `course-materials` | **Edit.** Everything here is visible, read-only, to all students. |
| `submissions` | See **every student's** `submit` folder, one folder per student |

## A typical practical session
1. Put a template notebook and its data in `course-materials/<course>/`, for example `course-materials/STA2101/week03/`.
2. Students copy it into their own folder, work on it, and copy the finished notebook into `submit`.
3. Open `submissions/<student>/` to read, run and comment on their work. To keep a snapshot at the deadline,
   ask the administrator to run a backup (`./manage.sh backup`).

## Accounts
The system administrator creates accounts from your class list (`manage.sh add-users`), and gives you the lecturer
role (`manage.sh lecturer add <you>`). With the university login, lecturers and staff get their role automatically.

## The examples folder
Your `examples` folder has the same notebooks as the students' (`01-first-steps`, `02-data-analysis`), plus this guide.
They're handy for a first-week demonstration. Notebooks for your own course belong in `course-materials/<course>/`.
To change the examples for the whole institution, ask the administrator (see `docs/EXAMPLES.md` in the
Classroom JupyterHub repository).

