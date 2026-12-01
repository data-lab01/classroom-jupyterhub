# Examples -- Classroom JupyterHub

*Packaged by Robert Bakyayita*

Every account comes with a ready-made `examples` folder, so students and lecturers can try JupyterHub in their first
minute and lecturers can check that a new installation works.

## What's included
| File | Who gets it | What it shows |
|---|---|---|
| `START-HERE.md` | everyone | A welcome: the folders, everyday tasks, and how to hand in work |
| `01-first-steps.ipynb` | everyone | Load a CSV with pandas, summary statistics, group summaries, a first bar chart |
| `02-data-analysis.ipynb` | everyone | A complete analysis: cross-tabulation, a chi-square test, logistic regression (odds ratios with 95% CIs), a figure, saving results |
| `data/health_survey.csv` | everyone | A **synthetic** health survey (made up for teaching: district, age, sex, bed-net use, malaria) |
| `LECTURER-GUIDE.md` | lecturers and admins only | Course materials, submissions, and a typical practical session |

The same guides are in this repository: [STUDENT-GUIDE.md](STUDENT-GUIDE.md) and [LECTURER-GUIDE.md](LECTURER-GUIDE.md).

## How users get them
- The examples are built into the notebook image (`wamarobert/classroom-notebook`, in `/opt/classroom/examples`).
- Each time a user's server starts, **new example files are copied** into `~/work/examples`.
  **Files the user already has are never overwritten**, so their own changes are safe.
- **To get a fresh copy:** rename or delete the `examples` folder (or a single file) and restart the server
  (**File → Hub Control Panel → Stop My Server → Start My Server**).

## Trying them (a two-minute test of a new installation)
1. Sign in, open `examples/01-first-steps.ipynb`, and choose **Run → Run All Cells**. You should see a table and a bar chart.
2. Open `02-data-analysis.ipynb` and run all cells. It ends by saving `bednet_results.csv`.
3. As a student, copy `bednet_results.csv` into `submit`. As a lecturer, check it appears in `submissions/<student>/`.

## Maintaining the examples (administrators and maintainers)
The examples live in [`notebook/examples/`](../notebook/examples) in the source repository.

**They are tested on every build.** The notebook image's Dockerfile runs every `*.ipynb` in `notebook/examples/`
from top to bottom, and **the build fails if any cell errors**. A broken example never reaches your users.
The check runs on **native** builds: the arm64 image is checked when built on Apple Silicon, and the amd64 image when
built on an Intel/AMD machine or by the GitHub Actions workflow. Emulated cross-platform builds skip it, because a
Python kernel can't start under emulation, and say so in the build log. When a
package update changes behaviour, you'll find out at build time and not in the middle of a class.

### Changing or adding an example
1. Edit or add files in `notebook/examples/`, for example `03-regression.ipynb` and its data in `notebook/examples/data/`.
   - Use relative paths (`data/myfile.csv`) so the notebook runs from the `examples` folder.
   - Use synthetic or openly licensed data only. Never use real student or patient data.
   - Keep notebooks quick (well under a minute), because they run during the build.
   - Put extra Python packages in `notebook/requirements.txt`.
2. Test the example while building:
   ```bash
   docker build -t <you>/classroom-notebook:test notebook     # runs every example; stops on the first error
   ```
3. Publish with a new version number (as in the README, or by pushing a tag for the GitHub workflow), and update the
   image tag in `docker-compose.yml`.
4. On the server, run `sudo ./manage.sh update`. Users get the new files the next time their server starts.

### Course-specific material
Examples are the same for everyone at the institution. For a particular course, lecturers should put notebooks
in **`course-materials/<course>/`** instead. This needs no rebuild, and students see it straight away (read-only).
