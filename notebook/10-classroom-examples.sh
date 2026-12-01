#!/bin/bash
# Classroom JupyterHub: give each user the examples and guide on first start (never overwrites).
if [ ! -e /home/jovyan/work/examples ] && [ -d /opt/classroom/examples ]; then
  cp -r /opt/classroom/examples /home/jovyan/work/examples
  [ "${CLASSROOM_ROLE:-student}" = lecturer ] || rm -f /home/jovyan/work/examples/LECTURER-GUIDE.md
fi
