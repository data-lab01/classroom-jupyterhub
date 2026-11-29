# Classroom JupyterHub

*Packaged by **Robert Bakyayita***

A ready-to-run JupyterHub for teaching. Students create their own accounts, the
lecturer approves them, and each student gets a private JupyterLab in the browser.

**Features**
- Students sign up with a username and password, and the lecturer approves each account
- Each student has their own isolated notebook server, with limits on memory and CPU
- A shared **course-materials** folder: students can read it, lecturers can edit it
- **Assignment submission**: students save into `submit/`, and the lecturer sees everyone's work
- HTTPS is set up automatically, using a free certificate from Let's Encrypt
- Your institution's name appears on every page

Docker images:
[`wamarobert/classroom-jupyterhub`](https://hub.docker.com/r/wamarobert/classroom-jupyterhub) ·
[`wamarobert/classroom-notebook`](https://hub.docker.com/r/wamarobert/classroom-notebook)

---

## What you need
- A Linux server (Ubuntu 22.04 or 24.04 recommended) with **Docker** installed:
  `curl -fsSL https://get.docker.com | sudo sh`
- Roughly **2 GB of RAM for each student working at the same time**, plus 2 GB for the system
- Ports **80 and 443** open in the firewall
- *(Recommended)* a domain name pointing at the server, such as `jupyter.umu.ac.ug`

## Install in 5 steps

**1. Put this folder on the server**
```bash
sudo mkdir -p /opt/classroom-jupyterhub
sudo cp -r . /opt/classroom-jupyterhub/      # run from inside this folder
cd /opt/classroom-jupyterhub
```

**2. Create your settings file**
```bash
sudo cp .env.example .env
sudo nano .env
```
Change only the 5 lines marked `<-- EDIT`. The example values are for
**Uganda Martyrs University, Nkozi**. Replace them with your own:

| Setting | What to put | Example |
|---|---|---|
| `INSTITUTION_NAME` | Your institution's name, shown on every page | `Uganda Martyrs University, Nkozi` |
| `SITE_ADDRESS` | The domain name (or IP address) students will use | `jupyter.umu.ac.ug` |
| `ADMIN_USERS` | The lecturer's username | `lecturer` |
| `COURSE_MATERIALS_DIR` | The full path to `course-materials` | `/opt/classroom-jupyterhub/course-materials` |
| `SUBMISSIONS_DIR` | The full path to `submissions` | `/opt/classroom-jupyterhub/submissions` |

**3. Give the student containers access to the shared folders**
```bash
sudo chown -R 1000:100 course-materials submissions
```

**4. Start it**
```bash
sudo docker compose up -d
```
The first start downloads about 2 GB and takes a few minutes.

**5. Create the lecturer account, before you share the link**
Open `https://<SITE_ADDRESS>/hub/signup` and sign up using **exactly** the username
you set in `ADMIN_USERS`. That account is approved automatically and becomes the admin.

Done! 🎉

---

## Daily use

| Who | Where | What |
|---|---|---|
| Students | `https://<SITE_ADDRESS>/hub/signup` | Create an account (first time only) |
| Students | `https://<SITE_ADDRESS>/hub/login` | Log in |
| Lecturer | **Authorize Users** in the menu | Approve new students |
| Lecturer | **Admin** in the menu | Delete users, stop or start student servers |
| Lecturer | `/hub/change-password/<username>` | Reset a student's password |

- **Course materials:** copy files into `course-materials/` on the server, or upload
  them in JupyterLab while logged in as the lecturer.
- **Submissions:** students save their work into `submit/`. The lecturer sees each
  student's work under `submissions/<username>/`, both in JupyterLab and on the server.
  To keep a copy at the deadline:
  `sudo cp -r submissions submissions-hw1-$(date +%F)`

## Common commands (run in `/opt/classroom-jupyterhub`)
```bash
sudo docker compose ps          # is it running?
sudo docker compose logs -f     # view the logs
sudo docker compose restart     # restart
sudo docker compose down        # stop (student files and accounts are kept)
```

**Updating to a new release:** in `docker-compose.yml`, change `1.0.0` in the three image
lines to the new version number, then run `sudo docker compose pull && sudo docker compose up -d`.
Student files and accounts are kept.

## Troubleshooting
- **The certificate didn't work / the browser shows a security warning:** check that the
  domain's DNS points at this server and that ports 80 and 443 are open. With an IP address
  instead of a domain, a one-time warning is normal. In that case also set `LAN_IP` to the same IP.
- **The lecturer isn't an admin:** the signup username must match `ADMIN_USERS` exactly.
- **Students can't save into `submit/`:** run step 3 again.

## Backups
Student files are stored in Docker volumes named `jupyterhub-user-<username>`. Accounts
are stored in the `jupyterhub-data` volume. Also back up the `course-materials/` and
`submissions/` folders.

## License
Released under the [MIT License](LICENSE). Copyright (c) 2026 Robert Bakyayita.
You are free to use, copy, modify and share this, including at public and private
institutions. Please keep the copyright and license notice.

---
Built on [JupyterHub](https://jupyter.org/hub) and the
[Jupyter Docker Stacks](https://jupyter-docker-stacks.readthedocs.io/), which are
separately licensed under the BSD 3-Clause license.
Packaged by **Robert Bakyayita**.
