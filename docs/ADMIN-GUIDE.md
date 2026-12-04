# Classroom JupyterHub · System administrator guide

*Version 2.0.1 · packaged by Robert Bakyayita · MIT License*

This guide is for the person who installs and runs Classroom JupyterHub for a university, faculty or department.
It covers planning, installation, accounts, daily operation, backups, upgrades, security and troubleshooting.
Commands are run on the server, in the install folder (`/opt/classroom-jupyterhub` by default), as root (`sudo`).

**Contents:** [1. Planning](#1-planning) · [2. Installation](#2-installation) · [3. Sign-in and accounts](#3-sign-in-and-accounts) ·
[4. The semester cycle](#4-the-semester-cycle) · [5. Daily operation](#5-daily-operation) · [6. Backups and restore](#6-backups-and-restore) ·
[7. Upgrades](#7-upgrades) · [8. Security](#8-security) · [9. Troubleshooting](#9-troubleshooting) · [10. Reference](#10-reference)

---

## 1. Planning

### Server
| | Minimum | Recommended for a class of 40 |
|---|---|---|
| Operating system | Linux with Docker (Ubuntu 22.04 or 24.04 recommended) | Ubuntu 24.04 LTS |
| CPU | 4 cores | 8–16 cores |
| Memory | 8 GB | 32–64 GB |
| Disk | 50 GB | 200 GB+ (users' files grow over the semester) |
| Network | Ports 80 and 443 reachable by users | A DNS name such as `jupyter.umu.ac.ug` |

**Memory rule of thumb:** about **1–2 GB per user working at the same time**, plus 2 GB for the system. Each user's
limit is set by `STUDENT_MEM_LIMIT` (default `2G`). Users who are signed in but idle are stopped after
`IDLE_TIMEOUT_SECONDS` (default 1 hour), which frees their memory. Their files are kept.

### Decisions to make before installing
| Decision | Options | Setting |
|---|---|---|
| How people sign in | **Local accounts** created from class lists, or the **university login** (SSO) | `AUTH_MODE=local` or `sso` |
| Web address | A DNS name (automatic HTTPS certificate) or an IP address on a campus network | `JUPYTERHUB_HOST` |
| Who administers it | One or more usernames | `ADMIN_USERS` |
| Name and text on the sign-in page | Your university's name and wording | See [CUSTOMISING.md](CUSTOMISING.md) |

---

## 2. Installation

```bash
# 1. Get the deployment kit out of the image
sudo docker run --rm -v /opt/classroom-jupyterhub:/kit wamarobert/classroom-jupyterhub:2.0.1 get-kit

# 2. Run the installer
sudo bash /opt/classroom-jupyterhub/install.sh
```

The installer:
1. checks the server (Docker, memory, disk, ports) and offers to install Docker if it is missing,
2. asks for the **institution name**, the **web address** and the **administrator username**,
3. writes `.env`, downloads the images and starts the hub and the HTTPS proxy,
4. creates the **administrator account** and prints its username and password.

**Unattended install** (for automation):
```bash
sudo bash /opt/classroom-jupyterhub/install.sh --yes \
  --name "Uganda Martyrs University, Nkozi" --host jupyter.umu.ac.ug --admin admin
```

**After installing:**
- [ ] Open `https://<your address>` and sign in as the administrator.
- [ ] Change the administrator password: **Change Password** in the top menu.
- [ ] Run `sudo ./manage.sh status`. Every line should show ✔.
- [ ] Set up nightly backups ([section 6](#6-backups-and-restore)).
- [ ] Create a test student account, sign in as that student, and run `examples/01-first-steps.ipynb`.

**Add-ons:** [Qubit Campus](https://github.com/data-lab01/qubit-campus) adds quantum computing labs to every account
with one extra command.

---

## 3. Sign-in and accounts

### Local accounts (`AUTH_MODE=local`, the default)
Create accounts in bulk from a text file, with one person per line and the name optional:
```
2024-B021-10123, Sarah Nakato
2024-B021-10124, Brian Ssempala
```
```bash
sudo ./manage.sh add-users students.txt               # students
sudo ./manage.sh add-users staff.txt --lecturer       # lecturers
```

| | |
|---|---|
| Username | The ID in **lowercase** (`2024-b021-10123`) |
| Password | Random, 10 characters, with look-alike characters (0/O, 1/l) left out |
| Output | `logins/<date>.csv` (the list) and `logins/<date>.html` (**printable login slips**, one per person) |
| Invalid or duplicate IDs | Skipped, with the reason written in the CSV |

Print the slips, cut them out, and hand them out in class. **`logins/` contains passwords:** it is readable by root only.
Delete old files once the slips have been handed out.

**Self-signup (optional):** set `ALLOW_SIGNUP=true` to show a sign-up page. New accounts wait until an administrator
approves them under **Authorize Users** in the top menu.

### University login (`AUTH_MODE=sso`)
Use your university's existing accounts through [Classroom Identity](https://github.com/data-lab01/classroom-identity)
(Keycloak with eduGAIN/SAML, LDAP/Active Directory, Microsoft 365 or Google).

1. On the identity server: `sudo ./manage.sh app-config jupyterhub`
2. Copy the printed `SSO_*` lines into `.env` and set `AUTH_MODE=sso`.
3. Run `sudo ./manage.sh start`.

Accounts are created the first time someone signs in. People with the university role **lecturer** or **staff** get
lecturer rights automatically. `ADMIN_USERS` lists the university usernames of the administrators. Passwords are managed
by the university, not here.

### Roles
| Role | Can do | How to give it |
|---|---|---|
| Student | Private files, read `course-materials`, hand in work in `submit` | The default |
| Lecturer | Everything a student can do, plus **edit `course-materials`** and **read every student's submissions** | `sudo ./manage.sh lecturer add <user>`, `--lecturer` when creating accounts, or the university role (SSO) |
| Administrator | Lecturer rights, plus the **Admin** page (users, servers) | `ADMIN_USERS` in `.env`, then `sudo ./manage.sh start` |

### Everyday account tasks
| Task | Command |
|---|---|
| A user forgot their password | `sudo ./manage.sh reset-password <user>`. Give the new password to the user privately. |
| Give or remove the lecturer role | `sudo ./manage.sh lecturer add <user>` / `lecturer remove <user>` |
| List everyone, with roles and last activity | `sudo ./manage.sh list-users` |
| Remove an account (files kept) | `sudo ./manage.sh remove-user <user>` |
| Remove an account and its files | `sudo ./manage.sh remove-user <user> --delete-files` |
| Add an administrator after installation | Add the username to `ADMIN_USERS`, run `sudo ./manage.sh start`, then `sudo ./manage.sh reset-password <user>` to give it a password (local mode) |

---

## 4. The semester cycle

**Before teaching starts**
- [ ] Get class lists from the registry or the lecturers, and run `add-users` for each class.
- [ ] Give lecturers their role (`--lecturer`).
- [ ] Check capacity: the largest class × `STUDENT_MEM_LIMIT` should fit in the server's memory, or make sure not
      everyone works at the same time.
- [ ] Take a backup and confirm it completes.
- [ ] Share the guides: [STUDENT-GUIDE.md](STUDENT-GUIDE.md) and [LECTURER-GUIDE.md](LECTURER-GUIDE.md). Every account
      also has them in `examples/`.

**During the semester**
- [ ] Check `sudo ./manage.sh status` daily, or after each large practical.
- [ ] Confirm that nightly backups run. `status` shows the date of the last backup.
- [ ] Before an assessment deadline, tell lecturers that a backup taken just after the deadline can serve as a
      snapshot of submissions.

**After the semester**
- [ ] Take a final backup and copy it off the server.
- [ ] Ask lecturers whether submissions must be kept (assessment regulations), then archive or clear `submissions/`.
- [ ] Remove the accounts of students who have left: `remove-user <user> --delete-files`, after the retention period.

---

## 5. Daily operation

| Command | What it does |
|---|---|
| `sudo ./manage.sh status` | Health check: services, website, sign-in mode, accounts, running user servers, last backup |
| `sudo ./manage.sh logs` | The hub's recent messages (`logs all` follows every service live) |
| `sudo ./manage.sh start` | Start everything, and **apply changes to `.env`** |
| `sudo ./manage.sh restart` | Restart the containers with the current settings (does **not** re-read `.env`) |
| `sudo ./manage.sh stop` | Stop everything (users' files are kept) |
| `sudo ./manage.sh update` | Download newer images and restart |

**The Admin page** (signed in as an administrator: **File → Hub Control Panel → Admin**) shows every user and lets you
start and stop their servers. Stopping a server frees its memory, and the user's files are kept.

**Restarting the hub does not stop users' servers.** Users who are working keep working, and their browser reconnects
automatically.

### Resource settings (`.env`)
| Setting | Default | Meaning |
|---|---|---|
| `STUDENT_MEM_LIMIT` | `2G` | Maximum memory per user server |
| `STUDENT_CPU_LIMIT` | `1` | Maximum CPU cores per user server |
| `IDLE_TIMEOUT_SECONDS` | `3600` | Stop a server after this long without activity (files are kept) |

Apply changes with `sudo ./manage.sh start`. They take effect the next time each user's server starts.

---

## 6. Backups and restore

`sudo ./manage.sh backup` saves, into `backups/<date>/`:
- all accounts and hub settings,
- **every user's files**, one archive per user,
- `course-materials/` and `submissions/`,
- a copy of `.env`.

The last 7 backups are kept (set `KEEP_BACKUPS` to change this). Backups are readable by root only.

**Nightly backups at 02:00:** run `sudo crontab -e` and add:
```
0 2 * * * cd /opt/classroom-jupyterhub && ./manage.sh backup >> backups/backup.log 2>&1
```

**Copy backups off the server.** A backup on the same disk does not protect against disk failure. For example:
```bash
rsync -a /opt/classroom-jupyterhub/backups/ backup-server:/srv/backups/jupyterhub/
```

**Restore** (this **replaces** all current accounts and files with the backup):
```bash
sudo ./manage.sh restore backups/2026-12-04_0200
```
Type `RESTORE` to confirm, or for scripts: `CONFIRM=RESTORE ./manage.sh restore <folder>`.

**Test a restore once a semester**, for example on a spare virtual machine, so you know it works before you need it.

---

## 7. Upgrades

Upgrades keep accounts, users' files, course materials, submissions and settings.

```bash
cd /opt/classroom-jupyterhub
sudo ./manage.sh backup
sudo docker run --rm -v "$PWD:/kit" wamarobert/classroom-jupyterhub:<new version> get-kit
sudo ./manage.sh update
```

`get-kit` replaces the kit files and keeps each old one as `<name>.previous`. It never touches `.env`. After an
upgrade, compare `.env` with the new `.env.example` for new settings. The [CHANGELOG](../CHANGELOG.md) lists what
changed in each version.

**Best time to upgrade:** between teaching periods, or in the evening. Users' running servers keep the old notebook
image until they restart.

---

## 8. Security

### What is built in
| Area | Protection |
|---|---|
| Isolation | Each user runs in their own container with their own private storage volume |
| Containers | No privilege escalation (`no-new-privileges`), no sudo, a process limit, and memory and CPU limits |
| Files | Course materials are read-only for students. Each student sees only their own `submit` folder. |
| Sign-in | Lockout after 5 failed attempts. Common passwords are rejected. Admin pages are for administrators only. |
| Secrets | `.env`, `logins/` and `backups/` are readable by root only. The hub's API token stays in its data volume. |
| Network | Only ports 80 and 443 are published. HTTPS uses a free Let's Encrypt certificate, renewed automatically. |

### Your checklist
- [ ] Use a DNS name so that HTTPS works with a trusted certificate. Never run it over plain HTTP on a public network.
- [ ] Change the administrator password after installation. Keep the number of administrators small.
- [ ] Keep the server updated: `sudo apt update && sudo apt upgrade`, monthly at least.
- [ ] Allow only ports 22 (SSH, preferably restricted to staff networks), 80 and 443 in the firewall.
- [ ] Delete `logins/*.csv` and `logins/*.html` once the slips have been handed out.
- [ ] Copy backups off the server, and restrict who can read them (they contain everyone's files).
- [ ] Prefer the university login (SSO) where possible, so accounts are disabled automatically when people leave.
- [ ] Follow your university's data-protection policy for student work and personal data.

---

## 9. Troubleshooting

**Start with `sudo ./manage.sh status`.** It checks every part and says what is wrong.

| Problem | Likely cause and fix |
|---|---|
| The website does not open | Check the DNS name points at the server and ports 80/443 are open. `sudo ./manage.sh logs all` shows Caddy's certificate messages. |
| Certificate warning in the browser | The DNS name was not reachable when Caddy asked for a certificate. Fix the DNS, then run `sudo ./manage.sh restart`. |
| A user cannot sign in | Usernames are **lowercase**, exactly as on the slip. Reset with `reset-password <user>`. After 5 wrong attempts, wait a few minutes. |
| "Spawn failed" or a user's server does not start | Usually not enough memory. Check `free -h`. Stop idle servers on the Admin page, lower `STUDENT_MEM_LIMIT`, or add memory. Details: `sudo ./manage.sh logs`. |
| Everything is slow during a practical | Too many users for the CPU or memory. Check `status`. Stagger groups, or raise the server's resources. |
| A student cannot save into `submit` | `sudo chown -R 1000:100 /opt/classroom-jupyterhub/submissions` |
| A change to `.env` has no effect | Run `sudo ./manage.sh start`, not `restart`. |
| University login error | Compare the `SSO_*` lines in `.env` with `./manage.sh app-info jupyterhub` on the identity server. |
| `reset-password` says "no such user" | The account does not exist yet. Create it with `add-users` (local mode). With SSO, passwords are managed by the university. |
| Disk full | `df -h`. Old backups are in `backups/`. Large user folders: check `docker system df -v`. |

**Getting help:** collect the output of `sudo ./manage.sh status` and `sudo ./manage.sh logs`, and open an issue at
<https://github.com/data-lab01/classroom-jupyterhub/issues>. Never post `.env`, passwords or `logins/` files.

---

## 10. Reference

### Files in the install folder
| File or folder | Purpose | Edit? |
|---|---|---|
| `.env` | **All your settings** | Yes |
| `docker-compose.yml` | Service definitions | No (replaced on upgrade) |
| `docker-compose.override.yml` | Optional local additions (add-ons such as Qubit Campus, custom colours) | Yes |
| `Caddyfile` | HTTPS proxy settings | No |
| `install.sh`, `manage.sh` | Installer and administration tool | No |
| `course-materials/` | Lecturers' shared files | Through JupyterHub |
| `submissions/` | Students' handed-in work | Through JupyterHub |
| `logins/` | Passwords and login slips (root only) | Delete when done |
| `backups/` | Backups (root only) | Copy off the server |

### All `manage.sh` commands
```
status                               Is everything running and healthy?
add-users <file> [--lecturer]        Create accounts (local mode), with passwords and printable slips
reset-password <user>                Give a user a new random password (local mode)
remove-user <user> [--delete-files]  Remove an account (files are kept unless --delete-files)
lecturer add|remove <user>           Give or take away the lecturer role
list-users                           Show all accounts
logs [all]                           Recent hub messages (or all logs, live)
backup | restore <folder>            Accounts, every user's files, course materials, submissions
update | stop | start | restart | uninstall [--purge]
```

### Related guides
[Customising](CUSTOMISING.md) · [Examples](EXAMPLES.md) · [Student guide](STUDENT-GUIDE.md) · [Lecturer guide](LECTURER-GUIDE.md)
