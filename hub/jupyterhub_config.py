"""
Classroom JupyterHub
Packaged by Robert Bakyayita.

Everything an institution needs to change is set through environment
variables (see .env.example) -- this file normally does not need editing.
"""
import os

c = get_config()  # noqa

# ---------- Branding ----------
c.JupyterHub.template_vars = {
    "institution_name": os.environ.get("INSTITUTION_NAME", "Classroom JupyterHub"),
    "author_name": "Robert Bakyayita",
}

# ---------- Login: students register with username + password ----------
c.JupyterHub.authenticator_class = "native"
c.NativeAuthenticator.open_signup = False          # admin must approve each new signup
c.NativeAuthenticator.minimum_password_length = 8
c.NativeAuthenticator.check_common_password = True # reject "password123" etc.
c.NativeAuthenticator.allowed_failed_logins = 5    # lock account briefly after 5 bad tries
c.NativeAuthenticator.seconds_before_next_try = 600
c.NativeAuthenticator.ask_email_on_signup = True
c.Authenticator.allow_all = True                   # anyone *approved* may log in
c.Authenticator.admin_users = set(filter(None, os.environ.get("ADMIN_USERS", "admin").split(",")))

# ---------- Each student gets their own isolated container ----------
c.JupyterHub.spawner_class = "dockerspawner.DockerSpawner"
c.DockerSpawner.image = os.environ.get("STUDENT_IMAGE", "wamarobert/classroom-notebook:1.0.0")
c.DockerSpawner.network_name = os.environ.get("DOCKER_NETWORK_NAME", "jupyterhub-network")
c.DockerSpawner.remove = True                      # container removed on stop; files persist in volume
c.DockerSpawner.notebook_dir = "/home/jovyan/work"
c.DockerSpawner.volumes = {"jupyterhub-user-{username}": "/home/jovyan/work"}
c.DockerSpawner.default_url = "/lab"
c.DockerSpawner.mem_limit = os.environ.get("STUDENT_MEM_LIMIT", "2G")
c.DockerSpawner.cpu_limit = float(os.environ.get("STUDENT_CPU_LIMIT", "1"))

# Shut down idle student servers (default: after 1 hour) to save resources
IDLE_TIMEOUT = int(os.environ.get("IDLE_TIMEOUT_SECONDS", "3600"))
c.JupyterHub.services = [{
    "name": "idle-culler",
    "command": ["python3", "-m", "jupyterhub_idle_culler", f"--timeout={IDLE_TIMEOUT}"],
}]
c.JupyterHub.load_roles = [{
    "name": "idle-culler",
    "scopes": ["list:users", "read:users:activity", "read:servers", "delete:servers"],
    "services": ["idle-culler"],
}]

# ---------- Hub networking & persistent state ----------
c.JupyterHub.hub_ip = "0.0.0.0"
c.JupyterHub.hub_connect_ip = "jupyterhub"
c.JupyterHub.cookie_secret_file = "/srv/jupyterhub/data/jupyterhub_cookie_secret"
c.JupyterHub.db_url = "sqlite:////srv/jupyterhub/data/jupyterhub.sqlite"

# ---------- Custom templates (adds "Authorize Users" + "Change Password" to the menu) ----------
c.JupyterHub.template_paths = ["/srv/jupyterhub/templates"]

# ---------- Shared course materials ----------
# Host folder mounted into every server at ~/work/course-materials.
# Students: read-only. Admins (teachers): read-write.
COURSE_DIR = os.environ.get("COURSE_MATERIALS_DIR")

def mount_course_materials(spawner):
    if not COURSE_DIR:
        return
    volumes = dict(spawner.volumes)
    volumes[COURSE_DIR] = {
        "bind": "/home/jovyan/work/course-materials",
        "mode": "rw" if spawner.user.admin else "ro",
    }
    spawner.volumes = volumes


# ---------- Assignment submissions ----------
# Students: ~/work/submit  -> <SUBMISSIONS_DIR>/<username>  (only their own folder)
# Admins:   ~/work/submissions -> <SUBMISSIONS_DIR>         (everyone's folders)
SUBMISSIONS_DIR = os.environ.get("SUBMISSIONS_DIR")      # path on the host
HUB_SUBMISSIONS = "/srv/submissions"                     # same folder, as seen by the hub

def mount_submissions(spawner):
    if not SUBMISSIONS_DIR:
        return
    volumes = dict(spawner.volumes)
    if spawner.user.admin:
        volumes[SUBMISSIONS_DIR] = {"bind": "/home/jovyan/work/submissions", "mode": "rw"}
    else:
        name = spawner.user.name
        if "/" in name or name in (".", ".."):
            raise ValueError(f"Unsafe username for a folder name: {name!r}")
        folder = os.path.join(HUB_SUBMISSIONS, name)
        os.makedirs(folder, exist_ok=True)
        try:
            os.chown(folder, 1000, 100)   # jovyan:users inside the student container (needed on Linux)
        except OSError:
            pass
        volumes[os.path.join(SUBMISSIONS_DIR, name)] = {"bind": "/home/jovyan/work/submit", "mode": "rw"}
    spawner.volumes = volumes

def pre_spawn(spawner):
    mount_course_materials(spawner)
    mount_submissions(spawner)

c.Spawner.pre_spawn_hook = pre_spawn
