# Official Jupyter image with Python, pandas, numpy, matplotlib, scikit-learn, etc.
FROM quay.io/jupyter/scipy-notebook:latest

LABEL org.opencontainers.image.title="Classroom JupyterHub - student notebook" \
      org.opencontainers.image.description="Per-student JupyterLab environment for Classroom JupyterHub." \
      org.opencontainers.image.authors="Robert Bakyayita" \
      org.opencontainers.image.vendor="Robert Bakyayita" \
      org.opencontainers.image.version="1.0.0" \
      org.opencontainers.image.licenses="MIT"

# Extra Python packages go in requirements.txt
COPY LICENSE /opt/classroom-jupyterhub/LICENSE
COPY --chown=${NB_UID}:${NB_GID} requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt
