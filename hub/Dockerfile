FROM quay.io/jupyterhub/jupyterhub:6.2.0

LABEL org.opencontainers.image.title="Classroom JupyterHub" \
      org.opencontainers.image.description="JupyterHub for universities: per-user containers, bulk accounts or university single sign-on, course materials, assignment submission, branded sign-in." \
      org.opencontainers.image.authors="Robert Bakyayita" \
      org.opencontainers.image.vendor="Robert Bakyayita" \
      org.opencontainers.image.version="2.0.1" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.source="https://github.com/data-lab01/classroom-jupyterhub"

RUN pip install --no-cache-dir dockerspawner==14.0.0 jupyterhub-nativeauthenticator==1.4.0 \
        oauthenticator==17.5.0 jupyterhub-idle-culler==2.0.0
COPY LICENSE /opt/classroom/LICENSE
COPY templates /srv/jupyterhub/templates
COPY jupyterhub_config.py /srv/jupyterhub/jupyterhub_config.py
COPY classroom-users get-kit /usr/local/bin/
COPY kit/ /opt/classroom/kit/
RUN chmod 755 /usr/local/bin/classroom-users /usr/local/bin/get-kit
WORKDIR /srv/jupyterhub
CMD ["jupyterhub", "-f", "/srv/jupyterhub/jupyterhub_config.py"]
