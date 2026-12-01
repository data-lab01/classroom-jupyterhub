#!/bin/bash
# Classroom JupyterHub: keep each user's ~/work/examples up to date.
# New example files from an updated image are added; files the user already has are never overwritten.
if [ -d /opt/classroom/examples ]; then
  mkdir -p /home/jovyan/work/examples
  cp -rn /opt/classroom/examples/. /home/jovyan/work/examples/ 2>/dev/null || true
  [ "${CLASSROOM_ROLE:-student}" = lecturer ] || rm -f /home/jovyan/work/examples/LECTURER-GUIDE.md
fi
