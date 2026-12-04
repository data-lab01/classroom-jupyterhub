# Classroom JupyterHub 2.0

*Packaged by **Robert Bakyayita** · MIT License*

A ready-to-run, multi-user **JupyterHub** for universities. Every student and researcher gets a private
JupyterLab in the browser, with course materials from their lecturers and one place to hand in assignments.
Accounts come from a class list or from the **university login** (eduGAIN, campus directory, Microsoft/Google).

**Features**
- **JupyterHub 6.2**, with a **private, locked-down container for each user** (memory, CPU and process limits, idle shutdown)
- A **scientific Python environment** (pandas, NumPy, SciPy, statsmodels, scikit-learn, matplotlib, seaborn, Excel/SPSS import),
  pinned so every installation is identical
- **Two sign-in modes:**
  - **Local accounts:** bulk creation from a student-ID list, with **printable login slips** and an optional self-signup page with approval
  - **University login:** single sign-on through [Classroom Identity](https://github.com/data-lab01/classroom-identity)
    (Keycloak). Lecturer and staff roles are applied automatically.
- **Course materials** (lecturers edit, students read), and **assignment submission** (a private `submit` folder for each student,
  with lecturers seeing everyone's)
- **Examples and guides** in every account: a first-steps notebook, a complete data analysis, and student and lecturer guides
- A **professional sign-in page**, with all text editable in `.env`
- **HTTPS** with Caddy, and full **backup and restore** that includes every user's files

The example settings are for **Uganda Martyrs University, Nkozi**.

Docker images (linux/amd64, linux/arm64):
[`wamarobert/classroom-jupyterhub`](https://hub.docker.com/r/wamarobert/classroom-jupyterhub) ·
[`wamarobert/classroom-notebook`](https://hub.docker.com/r/wamarobert/classroom-notebook)

---

## What's new in 2.0
| | 1.0 | 2.0 |
|---|---|---|
| Installing | Download a zip and edit files | `get-kit` and a guided `install.sh` from Docker Hub |
| Administration | Docker commands | `manage.sh`: status, accounts, lecturers, backup, restore, update |
| Accounts | Students self-register, and the first admin must sign up first | Bulk accounts with printable slips. The installer creates the administrator. |
| University login | — | Single sign-on with Classroom Identity (eduGAIN, LDAP, Microsoft, Google) |
| Lecturers | Only admins could edit course materials | A **lecturer role**: edit course materials and see all submissions |
| Sign-in page | The default | A branded two-panel design, with the text in `.env` |
| Examples | — | Example notebooks and guides in every account |
| Reproducibility | The notebook was built on `latest` | All versions are pinned |
| Security | Basic | Container hardening (no privilege escalation, process limits) and tested isolation |

---

## Documentation
| For | Guide |
|---|---|
| **Students** | [Student guide](docs/STUDENT-GUIDE.md): signing in, folders, handing in work, getting help |
| **Lecturers** | [Lecturer guide](docs/LECTURER-GUIDE.md): course materials, practical sessions, marking, semester checklists |
| **System administrators** | [Administrator guide](docs/ADMIN-GUIDE.md): planning, install, accounts, backups, upgrades, security, troubleshooting |
| | [Customising](docs/CUSTOMISING.md): university name, sign-in text, web address, colours · [Examples](docs/EXAMPLES.md) · [Changelog](CHANGELOG.md) |

## What you need
- A Linux server (Ubuntu 22.04 or 24.04 recommended) with Docker. The installer can install Docker for you.
- **About 1–2 GB of RAM per user working at the same time**, plus 2 GB for the system. 4 or more CPU cores, and 50 GB or more of disk.
- Ports **80** and **443**, and *(recommended)* a domain name such as `jupyter.umu.ac.ug`

## Install (for system administrators)
```bash
# 1. Get the deployment kit out of the image
sudo docker run --rm -v /opt/classroom-jupyterhub:/kit wamarobert/classroom-jupyterhub:2.0.1 get-kit

# 2. Run the installer (it asks for the institution name, web address and administrator username)
sudo bash /opt/classroom-jupyterhub/install.sh
```
The installer checks the server, writes the settings, starts everything and creates the **administrator account**.
It prints the administrator's username and password at the end.

**Unattended install:**
```bash
sudo bash /opt/classroom-jupyterhub/install.sh --yes --name "Uganda Martyrs University, Nkozi" --host jupyter.umu.ac.ug --admin admin
```

## Accounts

### Local accounts (`AUTH_MODE=local`, the default)
Make a text file with one person per line (the name is optional):
```
2024-B021-10123, Sarah Nakato
2024-B021-10124, Brian Ssempala
```
```bash
sudo ./manage.sh add-users students.txt               # students
sudo ./manage.sh add-users staff.txt --lecturer       # lecturers
```
- **Username** = the ID in lowercase. **Password** = random, 10 characters.
- The output is `logins/<date>.csv` and **printable slips**, `logins/<date>.html`.
- Users change their password with **Change Password** in the menu.
- To also offer a self-signup page, where new accounts wait for approval under **Authorize Users**, set `ALLOW_SIGNUP=true`.

### University login (`AUTH_MODE=sso`)
1. On the [Classroom Identity](https://github.com/data-lab01/classroom-identity) server: `sudo ./manage.sh app-config jupyterhub`
2. Paste the printed lines into `/opt/classroom-jupyterhub/.env` and set `AUTH_MODE=sso`:
   ```
   AUTH_MODE=sso
   SSO_ISSUER_URL=https://login.umu.ac.ug/realms/university
   SSO_CLIENT_ID=jupyterhub
   SSO_CLIENT_SECRET=...
   SSO_LABEL=Uganda Martyrs University, Nkozi login
   ```
3. Run `sudo ./manage.sh start`. Accounts are created at first sign-in. People with the university role
   **lecturer** or **staff** automatically get lecturer rights. `ADMIN_USERS` lists the university usernames of the administrators.

### Lecturers
Lecturers can **edit `course-materials`** (everyone else can only read it) and **see every student's
submissions** in `submissions/`. Give someone the role with `sudo ./manage.sh lecturer add <user>`, or with `--lecturer`
when creating accounts. Administrators always have lecturer rights.

## Folders each user sees
| Folder | Students | Lecturers |
|---|---|---|
| their own files | private | private |
| `examples/` | example notebooks and the student guide | the same, plus the lecturer guide |
| `course-materials/` | read and copy | **edit** |
| `submit/` | hand in work (only they and their lecturers can see it) | — |
| `submissions/` | — | **every student's submitted work** |

Guides: [docs/STUDENT-GUIDE.md](docs/STUDENT-GUIDE.md) · [docs/LECTURER-GUIDE.md](docs/LECTURER-GUIDE.md)

## Examples
Every account gets an `examples` folder, so people can start in their first minute:

| File | What it shows |
|---|---|
| `START-HERE.md` | A welcome: the folders, everyday tasks, and how to hand in work |
| `01-first-steps.ipynb` | Load a CSV with pandas, summarise it, make a first chart |
| `02-data-analysis.ipynb` | A complete analysis: a chi-square test, logistic regression with odds ratios, a figure, saving results |
| `data/health_survey.csv` | A synthetic (made-up) health survey to practise on |
| `LECTURER-GUIDE.md` | Lecturers and admins only: course materials, submissions, running a practical session |

- **Always working:** every example notebook is run during the image build, and the build fails if one breaks.
- **Kept up to date:** new examples from an updated image are added when a user's server starts. Users' own changes
  are never overwritten. To get a fresh copy, rename the `examples` folder and restart the server.
- **Your own examples:** edit `notebook/examples/` and rebuild. For a single course, use `course-materials/` (no rebuild needed).

Details: **[docs/EXAMPLES.md](docs/EXAMPLES.md)**

## Customising the sign-in page
The sign-in page has a light, clean design with your university's name. Edit `.env`, then run
`sudo ./manage.sh start` (not `restart`) and reload the page:

| Setting | Where it appears |
|---|---|
| `INSTITUTION_NAME` | The name at the top left, in the page footer and on the login slips |
| `LOGIN_TAGLINE` | The large headline on the left |
| `LOGIN_FEATURES` | The feature list on the left, separated by `;` |
| `LOGIN_SUBTITLE` | The line under "Sign in" |
| `LOGIN_NOTICE` | The notice at the bottom, e.g. "Authorised users only. All activity is logged." |

The name is also in `LOGIN_SUBTITLE`, so change both. Step-by-step instructions for changing the university name,
the web address and the colours: **[docs/CUSTOMISING.md](docs/CUSTOMISING.md)**

## Administration: `manage.sh`
| Command | What it does |
|---|---|
| `sudo ./manage.sh status` | Health check: services, website, sign-in mode, accounts, running user servers, last backup |
| `sudo ./manage.sh add-users <file> [--lecturer]` | Create accounts, and save the passwords and printable slips |
| `sudo ./manage.sh reset-password <user>` | Give a user a new random password |
| `sudo ./manage.sh remove-user <user> [--delete-files]` | Remove an account (files are kept unless you add `--delete-files`) |
| `sudo ./manage.sh lecturer add\|remove <user>` | Give or remove the lecturer role |
| `sudo ./manage.sh list-users` | All accounts, with roles and last activity |
| `sudo ./manage.sh backup` / `restore <folder>` | Accounts, **every user's files**, course materials and submissions |
| `sudo ./manage.sh update` / `stop` / `start` / `restart` / `uninstall [--purge]` | Service control |

**Nightly backups:** run `sudo crontab -e` and add this line:
`0 2 * * * cd /opt/classroom-jupyterhub && ./manage.sh backup >> backups/backup.log 2>&1`

## Security
| | |
|---|---|
| Isolation | Each user runs in their own container, with their own private storage volume |
| Container hardening | No privilege escalation (`no-new-privileges`), no sudo, a process limit, and memory and CPU limits |
| Course materials | Read-only for students. Each student only sees their own `submit` folder. |
| Sign-in | Brute-force lockout after 5 failed attempts. Common passwords are rejected. Admin pages are for admins only. |
| Secrets | `.env`, `logins/` and `backups/` are readable by root only. The hub's API token and secrets stay in its data volume. |
| Network | Only HTTPS (443) and HTTP (80) are published |

## Upgrading from 2.0.0 to 2.0.1
2.0.1 has a light sign-in page and lets `reset-password` give a password to an administrator added to `ADMIN_USERS`
after installation (see [CHANGELOG.md](CHANGELOG.md)). Accounts, files and settings are kept:
```bash
cd /opt/classroom-jupyterhub
sudo ./manage.sh backup
sudo docker run --rm -v "$PWD:/kit" wamarobert/classroom-jupyterhub:2.0.1 get-kit
sudo ./manage.sh update
```

## Upgrading from 1.0
2.0 keeps the same container, network and volume names, so **users' files, accounts, course materials and
submissions are kept**.
```bash
cd /opt/classroom-jupyterhub
sudo ./manage.sh backup 2>/dev/null || sudo cp -r . ../classroom-jupyterhub-1.0-backup     # 1.0 has no manage.sh
sudo docker run --rm -v "$PWD:/kit" wamarobert/classroom-jupyterhub:2.0.1 get-kit           # adds the new kit files
# In .env: rename SITE_ADDRESS to JUPYTERHUB_HOST (the old name still works), and add the new settings from .env.example
sudo docker compose up -d
```

## Building the images yourself
```bash
git clone https://github.com/data-lab01/classroom-jupyterhub.git && cd classroom-jupyterhub
./sync-kit.sh                                       # copy the kit into hub/kit/ (needed for get-kit)
docker buildx build --platform linux/amd64,linux/arm64 -t <you>/classroom-notebook:2.0.1 --push notebook
docker buildx build --platform linux/amd64,linux/arm64 -t <you>/classroom-jupyterhub:2.0.1 --push hub
```
| Folder | Contents |
|---|---|
| `hub/` | The hub image: pinned JupyterHub and authenticators, `jupyterhub_config.py`, the sign-in template and `classroom-users` |
| `notebook/` | The user image: `scipy-notebook` (pinned date tag), `requirements.txt` (add packages here) and `examples/` (run and checked on every build, see [docs/EXAMPLES.md](docs/EXAMPLES.md)) |
| root | The deployment kit: `docker-compose.yml`, `Caddyfile`, `.env.example`, `install.sh`, `manage.sh` and `docs/` |

**Automated builds:** [`.github/workflows/docker-publish.yml`](.github/workflows/docker-publish.yml) builds and publishes both
images for both platforms when you push a version tag (`git tag v2.0.1 && git push origin v2.0.1`). Add the repository secrets
`DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN` first. If you change the image names, also change them in `docker-compose.yml`.

## Troubleshooting
- **Start with** `sudo ./manage.sh status`.
- **A user's server doesn't start:** check `sudo ./manage.sh logs`. Usually the server is out of memory, in which case lower `STUDENT_MEM_LIMIT` or add RAM.
- **A student can't save into `submit`:** run `sudo chown -R 1000:100 /opt/classroom-jupyterhub/submissions`.
- **University login error:** check the `SSO_*` lines against `./manage.sh app-info jupyterhub` on the identity server.

---

## License
The kit and scripts are released under the [MIT License](LICENSE). © 2026 Robert Bakyayita. JupyterHub and the Jupyter Docker Stacks are
© Project Jupyter (BSD 3-Clause). This project isn't affiliated with or endorsed by Project Jupyter.

Packaged by **Robert Bakyayita**. Companion projects:
[Classroom Identity](https://github.com/data-lab01/classroom-identity) ·
[Classroom GitLab](https://github.com/data-lab01/classroom-gitlab) ·
[Classroom RStudio](https://github.com/data-lab01/classroom-rstudio) ·
[Classroom Overleaf](https://github.com/data-lab01/classroom-overleaf)
