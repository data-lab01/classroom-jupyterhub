FROM quay.io/jupyterhub/jupyterhub:6.2.0

LABEL org.opencontainers.image.title="Classroom JupyterHub" \
      org.opencontainers.image.description="JupyterHub for classrooms: student self-signup with admin approval, per-student containers, shared course materials and assignment submissions." \
      org.opencontainers.image.authors="Robert Bakyayita" \
      org.opencontainers.image.vendor="Robert Bakyayita" \
      org.opencontainers.image.version="1.0.0" \
      org.opencontainers.image.licenses="MIT"

RUN pip install --no-cache-dir dockerspawner jupyterhub-nativeauthenticator jupyterhub-idle-culler
COPY LICENSE /srv/jupyterhub/LICENSE
COPY templates /srv/jupyterhub/templates
COPY jupyterhub_config.py /srv/jupyterhub/jupyterhub_config.py
WORKDIR /srv/jupyterhub
CMD ["jupyterhub", "-f", "/srv/jupyterhub/jupyterhub_config.py"]
