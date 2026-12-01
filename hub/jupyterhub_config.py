"""
Classroom JupyterHub 2.0 -- packaged by Robert Bakyayita (MIT License).

Everything an institution changes is set in .env (see .env.example); this file
does not need editing. Two sign-in modes:
  AUTH_MODE=local  accounts created by the administrator (manage.sh add-users),
                   optional self-signup with approval (ALLOW_SIGNUP=true)
  AUTH_MODE=sso    the university login (Classroom Identity / Keycloak, eduGAIN, ...)
"""
import os
import secrets

c = get_config()  # noqa

env = os.environ.get
DATA = "/srv/jupyterhub/data"
INSTITUTION = env("INSTITUTION_NAME", "Classroom JupyterHub")
AUTH_MODE = (env("AUTH_MODE") or "local").strip().lower()
ADMINS = {u.strip().lower() for u in (env("ADMIN_USERS") or "").split(",") if u.strip()}

# ---------- Branding: every line on the sign-in page comes from .env ----------
c.JupyterHub.template_paths = ["/srv/jupyterhub/templates"]
c.JupyterHub.template_vars = {
    "institution_name": INSTITUTION,
    "login_tagline": env("LOGIN_TAGLINE") or "Python notebooks for teaching and research.",
    "login_features": [f.strip() for f in (env("LOGIN_FEATURES") or
        "Your own JupyterLab in the browser;Course materials from your lecturers;Hand in assignments in one place").split(";") if f.strip()],
    "login_subtitle": env("LOGIN_SUBTITLE") or "Students and staff sign in with their university account.",
    "login_notice": env("LOGIN_NOTICE") or "Authorised users only. All activity is logged.",
    "auth_mode": AUTH_MODE,
    "author_name": "Robert Bakyayita",
}

# ---------- Sign-in ----------
c.Authenticator.admin_users = ADMINS
c.Authenticator.allow_all = True
if AUTH_MODE == "sso":
    issuer = (env("SSO_ISSUER_URL") or "").rstrip("/")
    if not issuer:
        raise SystemExit("AUTH_MODE=sso needs SSO_ISSUER_URL, SSO_CLIENT_ID and SSO_CLIENT_SECRET in .env "
                         "(on the identity server run: ./manage.sh app-config jupyterhub).")
    if not env("JUPYTERHUB_CRYPT_KEY"):
        raise SystemExit("AUTH_MODE=sso needs JUPYTERHUB_CRYPT_KEY in .env (install.sh generates it).")
    c.JupyterHub.authenticator_class = "generic-oauth"
    c.GenericOAuthenticator.login_service = env("SSO_LABEL") or f"{INSTITUTION} login"
    c.GenericOAuthenticator.client_id = env("SSO_CLIENT_ID") or "jupyterhub"
    c.GenericOAuthenticator.client_secret = env("SSO_CLIENT_SECRET") or ""
    c.GenericOAuthenticator.oauth_callback_url = f"https://{env('JUPYTERHUB_HOST') or 'localhost'}/hub/oauth_callback"
    c.GenericOAuthenticator.authorize_url = f"{issuer}/protocol/openid-connect/auth"
    c.GenericOAuthenticator.token_url = f"{issuer}/protocol/openid-connect/token"
    c.GenericOAuthenticator.userdata_url = f"{issuer}/protocol/openid-connect/userinfo"
    c.GenericOAuthenticator.logout_redirect_url = f"{issuer}/protocol/openid-connect/logout"
    c.GenericOAuthenticator.scope = ["openid", "profile", "email"]
    c.GenericOAuthenticator.username_claim = "preferred_username"
    c.GenericOAuthenticator.allow_all = True
    c.GenericOAuthenticator.enable_auth_state = True
    # University roles (student / lecturer / staff) become JupyterHub groups
    c.GenericOAuthenticator.manage_groups = True
    def university_roles(auth_state):
        # keep the university roles; drop identity-server internals such as offline_access
        roles = (auth_state.get("oauth_user") or {}).get("roles") or []
        return [r for r in roles if not (r.startswith("default-roles-") or r in ("offline_access", "uma_authorization"))]
    c.GenericOAuthenticator.auth_state_groups_key = university_roles
else:
    c.JupyterHub.authenticator_class = "native"
    c.NativeAuthenticator.open_signup = False                 # self-signups wait for admin approval
    c.NativeAuthenticator.enable_signup = (env("ALLOW_SIGNUP") or "false").lower() == "true"
    c.NativeAuthenticator.minimum_password_length = 8
    c.NativeAuthenticator.check_common_password = True
    c.NativeAuthenticator.allowed_failed_logins = 5
    c.NativeAuthenticator.seconds_before_next_try = 600
    c.NativeAuthenticator.ask_email_on_signup = False

# ---------- One private, locked-down container per user ----------
c.JupyterHub.spawner_class = "dockerspawner.DockerSpawner"
c.DockerSpawner.image = env("STUDENT_IMAGE") or "wamarobert/classroom-notebook:2.0.0"
c.DockerSpawner.network_name = env("DOCKER_NETWORK_NAME") or "jupyterhub-network"
c.DockerSpawner.remove = True
c.DockerSpawner.notebook_dir = "/home/jovyan/work"
c.DockerSpawner.volumes = {"jupyterhub-user-{username}": "/home/jovyan/work"}
c.DockerSpawner.default_url = "/lab"
c.DockerSpawner.mem_limit = env("STUDENT_MEM_LIMIT") or "2G"
c.DockerSpawner.cpu_limit = float(env("STUDENT_CPU_LIMIT") or "1")
c.DockerSpawner.extra_host_config = {"pids_limit": 512, "security_opt": ["no-new-privileges:true"]}
c.DockerSpawner.environment = {"GRANT_SUDO": "no"}

# Idle servers are stopped (files are kept)
c.JupyterHub.services = [
    {"name": "idle-culler",
     "command": ["python3", "-m", "jupyterhub_idle_culler", f"--timeout={int(env('IDLE_TIMEOUT_SECONDS') or '3600')}"]},
]
c.JupyterHub.load_roles = [
    {"name": "idle-culler", "scopes": ["list:users", "read:users:activity", "read:servers", "delete:servers"],
     "services": ["idle-culler"]},
]

# A private API token for the classroom tools (manage.sh), created once and kept with the hub data
token_file = os.path.join(DATA, "classroom-api-token")
if not os.path.exists(token_file):
    os.makedirs(DATA, exist_ok=True)
    with open(token_file, "w") as f:
        f.write(secrets.token_hex(32))
    os.chmod(token_file, 0o600)
c.JupyterHub.services.append({"name": "classroom-admin", "api_token": open(token_file).read().strip()})
c.JupyterHub.load_roles.append({"name": "classroom-admin", "services": ["classroom-admin"],
                                "scopes": ["admin:users", "admin:groups", "admin:servers", "list:users", "groups"]})
if AUTH_MODE != "sso":
    c.JupyterHub.load_groups = {"lecturers": {"users": []}}   # in sso mode, groups come from university roles

# ---------- Hub ----------
c.JupyterHub.hub_ip = "0.0.0.0"
c.JupyterHub.hub_connect_ip = "jupyterhub"
c.JupyterHub.cleanup_servers = False          # restarting or updating the hub keeps users' servers running
c.JupyterHub.cookie_secret_file = os.path.join(DATA, "jupyterhub_cookie_secret")
c.JupyterHub.db_url = f"sqlite:///{DATA}/jupyterhub.sqlite"

# ---------- Course materials, submissions and roles ----------
COURSE_DIR = env("COURSE_MATERIALS_DIR")        # host path
SUBMISSIONS_DIR = env("SUBMISSIONS_DIR")        # host path
HUB_SUBMISSIONS = "/srv/submissions"            # the same folder, as seen by the hub


def is_teacher(user):
    groups = {g.name for g in user.groups}
    return user.admin or bool(groups & {"lecturers", "lecturer", "staff"})


def pre_spawn(spawner):
    user = spawner.user
    teacher = is_teacher(user)
    volumes = dict(spawner.volumes)
    if COURSE_DIR:
        # students read, lecturers edit
        volumes[COURSE_DIR] = {"bind": "/home/jovyan/work/course-materials", "mode": "rw" if teacher else "ro"}
    if SUBMISSIONS_DIR:
        if teacher:
            # lecturers see every student's submitted work
            volumes[SUBMISSIONS_DIR] = {"bind": "/home/jovyan/work/submissions", "mode": "rw"}
        else:
            name = user.name
            if "/" in name or name.startswith("."):
                raise ValueError(f"Unsafe username for a folder name: {name!r}")
            folder = os.path.join(HUB_SUBMISSIONS, name)
            os.makedirs(folder, exist_ok=True)
            try:
                os.chown(folder, 1000, 100)      # jovyan:users inside the notebook container
            except OSError:
                pass
            volumes[os.path.join(SUBMISSIONS_DIR, name)] = {"bind": "/home/jovyan/work/submit", "mode": "rw"}
    spawner.volumes = volumes
    spawner.environment = dict(spawner.environment, CLASSROOM_ROLE="lecturer" if teacher else "student",
                               CLASSROOM_INSTITUTION=INSTITUTION)


c.Spawner.pre_spawn_hook = pre_spawn
