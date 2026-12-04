# Lecturer guide · Classroom JupyterHub

*For lecturers: this guide is shown only to lecturers and administrators · packaged by Robert Bakyayita*

Classroom JupyterHub gives every student their own JupyterLab, and gives you one place to share materials and
collect work. As a lecturer you can do everything students can, plus:

| Folder | What you can do |
|---|---|
| `course-materials` | **Edit.** Everything here is visible, read-only, to all students. |
| `submissions` | See **every student's** `submit` folder, one folder per student |

## Before the semester
- [ ] Send your class list to the system administrator (one student ID per line, optionally with the name). They create
      the accounts and give you printable login slips, or with the university login, accounts are created automatically.
- [ ] Check you have the lecturer role: you should see `course-materials` as editable and a `submissions` folder.
- [ ] Create a folder for your course, for example `course-materials/STA2101/`.
- [ ] Try your first practical as a student would. Ask the administrator for a test student account if needed.
- [ ] Tell the administrator the size of your largest practical session, so the server has enough capacity.

## A typical practical session
1. Put a template notebook and its data in `course-materials/<course>/`, for example `course-materials/STA2101/week03/`.
2. Students **copy** it into their own folder (they cannot change the original), work on it, and copy the finished
   notebook into `submit`.
3. Open `submissions/<student>/` to read, run and comment on their work.

**Tips for a smooth session**
- In the first session, hand out the login slips and ask everyone to change their password and run
  `examples/01-first-steps.ipynb`. This finds sign-in problems early.
- Ask students to name their files consistently, for example `<course>-<week>-<student ID>.ipynb`.
- Keep datasets small enough for a student's memory limit (usually 2 GB). Put large shared data in `course-materials`
  instead of asking each student to upload it.
- Pin package versions in your own instructions if results must match exactly.

## Collecting and marking work
- Each student has a folder in `submissions/` named after their username.
- To keep a snapshot of the work at the deadline, ask the administrator to take a backup just after the deadline.
- Open a student's notebook and use **Kernel → Restart Kernel and Run All Cells** to check that it runs.
- Write feedback in a Markdown cell at the top of a copy of their notebook, or in your usual marking system.
- Students' work is personal data. Do not copy it to unofficial places, and follow your university's assessment and
  data-protection rules.

## Accounts and roles
The system administrator creates accounts from your class list (`manage.sh add-users`) and gives you the lecturer
role (`manage.sh lecturer add <you>`). With the university login, lecturers and staff get their role automatically.
For a forgotten student password, contact the administrator. Never ask a student for their password.

## The examples folder
Your `examples` folder has the same notebooks as the students' (`01-first-steps`, `02-data-analysis`), plus this guide.
They're handy for a first-week demonstration. Notebooks for your own course belong in `course-materials/<course>/`.
To change the examples for the whole institution, ask the administrator (see `docs/EXAMPLES.md` in the
Classroom JupyterHub repository).

## At the end of the semester
- [ ] Download or archive what you need from `submissions/` according to your department's retention rules.
- [ ] Tell the administrator which accounts and submissions can be removed.
- [ ] Tidy `course-materials/<course>/` for next year.
