# Welcome to Classroom JupyterHub

*Student guide · Classroom JupyterHub packaged by Robert Bakyayita*

Classroom JupyterHub gives you your own JupyterLab in the browser, with Python and the main data-science
packages already installed. There is nothing to install on your computer: any up-to-date browser works, on a
laptop, a lab computer or a tablet.

## Signing in for the first time
1. Open the web address on your login slip (or the one your lecturer gives you).
2. Type your **username exactly as shown, in lowercase** (for example `2024-b021-10123`), and your password.
   If your university uses its own login, click the university-login button instead.
3. Your server starts. This takes a few seconds, and JupyterLab opens.
4. **Change your password straight away:** **File → Hub Control Panel → Change Password**.
   (With the university login, change it at the university instead.)

Keep your password private. Never share your account. Your lecturers can see the work you hand in, not your password.

## Your folders
| Folder | What it is |
|---|---|
| `examples` | Example notebooks and this guide (yours to change) |
| `course-materials` | Files from your lecturers. You can **read and copy** them, but not change them. |
| `submit` | Put finished assignments here. Only you and your lecturers can see them. |
| everything else | Your private work. Other students can't see it. |

## Try the examples
| File | What you learn |
|---|---|
| `01-first-steps.ipynb` | Load data with pandas, summarise it, make a chart |
| `02-data-analysis.ipynb` | A complete analysis: a chi-square test, logistic regression, a figure, saving results |

Open a notebook by double-clicking it on the left. Run a cell with **Shift+Enter**, or everything with
**Run → Run All Cells**. The data in `data/health_survey.csv` are **synthetic** (made up for teaching).

## Everyday tasks
- **Upload data:** drag files onto the file browser on the left (CSV, Excel and more).
- **New notebook:** **File → New → Notebook**, then choose **Python 3**.
- **Hand in work:** right-click a file → **Copy**, then open `submit` and **Paste**.
- **Download:** right-click a file → **Download**.
- **Packages:** pandas, NumPy, SciPy, statsmodels, scikit-learn, matplotlib and seaborn are installed.
  For anything else, run `%pip install <name>` in a cell. It's installed just for you, until your server stops.
- **Sign out:** **File → Log Out**, especially on a shared computer.

## Handing in assignments
1. Finish your notebook and run it from top to bottom (**Kernel → Restart Kernel and Run All Cells**), so your lecturer
   sees the same results you do.
2. Name it clearly, for example `STA2101-week03-2024-b021-10123.ipynb`.
3. Copy it into `submit` before the deadline. You can replace it until the deadline. After that, follow your
   lecturer's instructions.

Hand in only your own work. Copying another student's notebook breaks your university's academic-integrity rules,
even when only the names are changed.

## Your work is safe
- Files save automatically, and with **Ctrl+S**. They are kept when you sign out or close the browser.
- If you're idle for a long time, your server is paused. Your files are kept, and it starts again when you sign in.
- **Your copy of the examples is yours.** New examples appear automatically when your server starts, but your
  changes are never overwritten. To get a fresh copy of a file, rename yours and restart your server
  (**File → Hub Control Panel → Stop My Server**, then **Start My Server**).
- Keep a copy of important work (for example your project) on your own computer: right-click → **Download**.

## If something goes wrong
| Problem | What to do |
|---|---|
| "Invalid username or password" | Type the username in lowercase, exactly as on the slip. After 5 wrong attempts, wait a few minutes. |
| A notebook is stuck or very slow | **Kernel → Restart Kernel**, then run the cells again. |
| "Kernel died" or out of memory | Your server has a memory limit. Use smaller data or close other notebooks (**Running** tab on the left). |
| Your server won't start | Wait a minute and sign in again. If it still fails, tell your lecturer or the IT help desk. |
| Forgotten password | Ask your lecturer or the IT help desk for a new one. |

When you ask for help, say what you were doing, the exact error message, and your username (never your password).
