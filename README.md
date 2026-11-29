# Classroom JupyterHub

*By **Robert Bakyayita** · MIT License*

A ready-to-run JupyterHub for teaching. Students create their own accounts, the
lecturer approves them, and each student gets a private JupyterLab in the browser.
It includes shared course materials, assignment submission, and automatic HTTPS.

## 👉 Institutions: start here
Download the **[latest release](../../releases/latest)** (`classroom-jupyterhub.zip`),
or use the [`release/classroom-jupyterhub`](release/classroom-jupyterhub) folder.
Then follow its **[README](release/classroom-jupyterhub/README.md)**. You edit 5 settings
and run one command. You don't need to build anything, because the images are on Docker Hub:

- [`wamarobert/classroom-jupyterhub`](https://hub.docker.com/r/wamarobert/classroom-jupyterhub): the hub, which handles logins, admin pages and branding
- [`wamarobert/classroom-notebook`](https://hub.docker.com/r/wamarobert/classroom-notebook): each student's JupyterLab

Both images run on Intel/AMD (amd64) and ARM (arm64) servers.

## Features
- Students sign up with a username and password, and the lecturer approves each account
  (powered by NativeAuthenticator)
- Each student has their own isolated container, with limits on memory and CPU (powered by DockerSpawner)
- A **course-materials** folder: students can read it, lecturers can edit it
- **Assignment submission**: each student has a private `submit/` folder, and the lecturer sees everyone's work
- Idle servers shut down automatically
- HTTPS through Caddy, using Let's Encrypt for domains or a local certificate for IP addresses
- The institution's name appears on every page

## Repository layout
| Path | What it is |
|---|---|
| `release/classroom-jupyterhub/` | **The kit for institutions** (uses the published images) |
| `hub/` | The source of the hub image: config, templates, Dockerfile |
| `student-image/` | The source of the student image. Add Python packages to `requirements.txt` |
| `docker-compose.yml`, `Caddyfile` | Run from source, for development |

## Developing / building your own version
```bash
cp .env.example .env          # edit the paths
docker compose up -d --build  # builds both images locally and starts everything
```
Publishing a new version for amd64 and arm64:
```bash
docker buildx build --platform linux/amd64,linux/arm64 \
  -t <you>/classroom-notebook:1.0.1 --push student-image
docker buildx build --platform linux/amd64,linux/arm64 \
  -t <you>/classroom-jupyterhub:1.0.1 --push hub
```
Then update the version in `release/classroom-jupyterhub/docker-compose.yml`.

## License
[MIT](LICENSE) © 2026 Robert Bakyayita. Built on [JupyterHub](https://jupyter.org/hub)
and the [Jupyter Docker Stacks](https://jupyter-docker-stacks.readthedocs.io/)
(BSD 3-Clause).
