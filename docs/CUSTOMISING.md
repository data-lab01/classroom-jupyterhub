# Customising Classroom JupyterHub for your university

*Classroom JupyterHub 2.0.1 · packaged by Robert Bakyayita*

Everything your university changes is in one file, **`.env`**, in the install folder (normally
`/opt/classroom-jupyterhub`). You never need to edit `docker-compose.yml` or rebuild an image to change the name or
the text. The example values are for **Uganda Martyrs University, Nkozi**.

---

## 1. Change the university name

### When installing
The installer asks for the name. Unattended:

```bash
sudo bash /opt/classroom-jupyterhub/install.sh --yes \
  --name "Makerere University" --host jupyter.mak.ac.ug --admin admin
```

### After installing
1. Open the settings file:
   ```bash
   cd /opt/classroom-jupyterhub
   sudo nano .env
   ```
2. Change these lines. The name appears in **two** of them, so change both:
   ```ini
   INSTITUTION_NAME=Makerere University
   LOGIN_SUBTITLE=Students and staff of Makerere University.
   ```
   If you use the university login (`AUTH_MODE=sso`), also change the button text:
   ```ini
   SSO_LABEL=Makerere University login
   ```
3. Save (**Ctrl + O**, **Enter**, **Ctrl + X** in nano) and apply the change:
   ```bash
   sudo ./manage.sh start
   ```
4. Reload the sign-in page. If the old name is still shown, force a reload with **Ctrl + Shift + R**
   (**Cmd + Shift + R** on a Mac).

> **Use `start`, not `restart`.** `./manage.sh start` re-reads `.env` and recreates the hub with the new settings.
> `./manage.sh restart` only restarts the running containers and keeps the **old** settings.

Signed-in users are not interrupted. The hub restarts in a few seconds, and running notebook servers keep running.

### Where the name appears
| Place | Updated |
|---|---|
| Sign-in page, top left (`INSTITUTION_NAME`) | At once |
| Line under "Sign in" (`LOGIN_SUBTITLE`) | At once |
| Footer of the hub pages (Home, Admin, Change Password) | At once |
| University-login button (`SSO_LABEL`, SSO mode only) | At once |
| Printable login slips from `./manage.sh add-users` | **New** slips only: slips printed earlier keep the old name |
| `./manage.sh status` heading | At once |
| Inside users' notebooks (the `CLASSROOM_INSTITUTION` variable) | The next time each user's server starts |

### Rules for the name
- Spaces, commas, full stops, brackets, apostrophes and accented letters are fine: `Université de Kinshasa (UNIKIN)`.
- Do **not** use double quotes `"` or a dollar sign `$`. The installer refuses `"`, and Docker Compose would read `$`
  as a variable.
- Do not put quotes around the value: write `INSTITUTION_NAME=Makerere University`, not `INSTITUTION_NAME="Makerere University"`.

### Change it with one command
For scripts, or many servers at once:

```bash
cd /opt/classroom-jupyterhub
NEW="Makerere University"
sudo sed -i -e "s|^INSTITUTION_NAME=.*|INSTITUTION_NAME=$NEW|" \
            -e "s|^LOGIN_SUBTITLE=.*|LOGIN_SUBTITLE=Students and staff of $NEW.|" .env
sudo ./manage.sh start
```

---

## 2. The other text on the sign-in page
All of these are in `.env`. Apply changes with `sudo ./manage.sh start`.

| Setting | Where it appears | Example |
|---|---|---|
| `LOGIN_TAGLINE` | The large headline on the left | `Python notebooks for teaching and research.` |
| `LOGIN_FEATURES` | The feature list on the left, separated by `;` (up to about 5 fit) | `Your own JupyterLab in the browser;Course materials from your lecturers` |
| `LOGIN_SUBTITLE` | The line under "Sign in" | `Students and staff of Makerere University.` |
| `LOGIN_NOTICE` | The notice at the bottom | `Authorised users only. All activity is logged.` |
| `SSO_LABEL` | The university-login button (SSO mode) | `Makerere University login` |

On a phone or a narrow window, the left panel shows only the name and the headline.

---

## 3. The web address
To move the hub to a new address, such as `jupyter.mak.ac.ug`:

1. Point the new name at the server in your DNS.
2. In `.env`, set `JUPYTERHUB_HOST=jupyter.mak.ac.ug`.
3. Run `sudo ./manage.sh start`. Caddy gets a new HTTPS certificate automatically, which takes up to a minute.

If you use the university login (SSO), also update the redirect address in the identity server
(`./manage.sh app-config jupyterhub` on Classroom Identity). Login slips printed earlier show the old address.

---

## 4. Colours (advanced)
The sign-in page has a light colour scheme: a pale blue-grey left panel, a white sign-in area, a red logo and
icons, and a blue button. To use your university's colours, give the hub your own copy of the page.

1. Copy the page out of the running hub:
   ```bash
   cd /opt/classroom-jupyterhub
   sudo mkdir -p custom
   sudo docker cp jupyterhub:/srv/jupyterhub/templates/page.html custom/page.html
   ```
2. In `custom/page.html`, change the colour values on the `:root` line near the top:

   | Variable | What it colours | Default |
   |---|---|---|
   | `--sl-left` | Left panel background | `#eef3f8` |
   | `--sl-right` | Sign-in area background | `#ffffff` |
   | `--sl-text` / `--sl-muted` | Main text / secondary text | `#1d2733` / `#5c6773` |
   | `--sl-red` | Logo tile and feature icons (your main brand colour) | `#d9472f` |
   | `--sl-teal` / `--sl-teal-hover` | Sign In button, links, input focus | `#1f78a8` / `#17628b` |
   | `--sl-ink` | Text on the Sign In button | `#ffffff` |
   | `--sl-input` / `--sl-input-line` | Input boxes and their borders | `#ffffff` / `#c9d1da` |
   | `--sl-line` | Divider lines | `#dde3ea` |

   Keep enough contrast. Dark text on light backgrounds, and white text on the button, should stay easy to read.
3. Create (or add to) **`docker-compose.override.yml`** in the install folder:
   ```yaml
   services:
     jupyterhub:
       volumes:
         - ./custom/page.html:/srv/jupyterhub/templates/page.html:ro
   ```
   If the file already exists (for example from **Qubit Campus**), add the `volumes:` lines under its existing
   `jupyterhub:` section instead of creating a second one:
   ```yaml
   services:
     notebook-image:
       image: wamarobert/qubit-campus-notebook:1.0.0
     jupyterhub:
       environment:
         STUDENT_IMAGE: wamarobert/qubit-campus-notebook:1.0.0
       volumes:
         - ./custom/page.html:/srv/jupyterhub/templates/page.html:ro
   ```
4. Run `sudo ./manage.sh start` and reload the page.

To undo it, remove those `volumes:` lines and run `sudo ./manage.sh start` again. After upgrading Classroom JupyterHub,
copy a fresh `page.html` (step 1) and re-apply your colours, so you also get any improvements to the page.

---

## 5. The example notebooks
The examples every user gets (`examples/` in each account) are described in [EXAMPLES.md](EXAMPLES.md). For one course,
lecturers put notebooks in **`course-materials`**: no rebuild needed. To change the examples for the whole university,
edit `notebook/examples/` in this repository and rebuild the notebook image.

---

## Check your changes
```bash
sudo ./manage.sh status                                           # the heading shows the new name
curl -s https://jupyter.mak.ac.ug/hub/login | grep -o 'Makerere[^<]*' | head -3
```

| Problem | Fix |
|---|---|
| The old name is still on the page | You ran `restart`: run `sudo ./manage.sh start`. Then force a browser reload (Ctrl + Shift + R). |
| `Set INSTITUTION_NAME in .env` error | The line is missing or empty in `.env`. Add `INSTITUTION_NAME=Your University`. |
| Part of the name is missing | The name contains `$` or `"`. Remove them. |
| The colours did not change | Check the `volumes:` line in `docker-compose.override.yml` (indentation matters in YAML), then run `sudo ./manage.sh start`. |
