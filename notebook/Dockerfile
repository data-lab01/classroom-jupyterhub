FROM quay.io/jupyter/scipy-notebook:2026-11-30

LABEL org.opencontainers.image.title="Classroom JupyterHub - notebook" \
      org.opencontainers.image.description="Per-user JupyterLab for Classroom JupyterHub: scientific Python, examples and guides." \
      org.opencontainers.image.authors="Robert Bakyayita" \
      org.opencontainers.image.vendor="Robert Bakyayita" \
      org.opencontainers.image.version="2.0.0" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.source="https://github.com/data-lab01/classroom-jupyterhub"

COPY --chown=${NB_UID}:${NB_GID} requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt && rm /tmp/requirements.txt
USER root
COPY LICENSE /opt/classroom/LICENSE
COPY examples/ /opt/classroom/examples/
COPY 10-classroom-examples.sh /usr/local/bin/before-notebook.d/10-classroom-examples.sh
RUN chmod 755 /usr/local/bin/before-notebook.d/10-classroom-examples.sh && chmod -R a+rX /opt/classroom
USER ${NB_UID}

# Keep the examples working: every example notebook is run during the build, and the build fails if one breaks
RUN mkdir /tmp/example-check && cp -r /opt/classroom/examples/. /tmp/example-check/ && cd /tmp/example-check && \
    for nb in *.ipynb; do \
      echo "Checking example $nb" && \
      jupyter nbconvert --to notebook --execute --ExecutePreprocessor.timeout=600 --ExecutePreprocessor.startup_timeout=600 --output "/tmp/checked-$nb" "$nb" || exit 1; \
    done && \
    rm -rf /tmp/example-check /tmp/checked-* "/home/${NB_USER}/.cache" "/home/${NB_USER}/.local/share/jupyter/runtime"
