# Changelog

## 2.0.1 (2026-12-04)
- **Light sign-in page.** A pale blue-grey left panel, a white sign-in area, dark text and a stronger blue
  Sign In button replace the dark design, for better readability. The colours are CSS variables, so a university can
  use its own (see [docs/CUSTOMISING.md](docs/CUSTOMISING.md)).
- The "unsecured HTTP" warning on the sign-in page is shown in a readable amber box (it only appears without HTTPS).
- `./manage.sh reset-password <user>` now also works for an administrator added to `ADMIN_USERS` after installation
  (before, it said "no such user").
- New guide: [docs/CUSTOMISING.md](docs/CUSTOMISING.md): changing the university name, the sign-in text, the web
  address and the colours.
- New **system administrator guide** ([docs/ADMIN-GUIDE.md](docs/ADMIN-GUIDE.md)) and a documentation index
  ([docs/README.md](docs/README.md)). The student and lecturer guides are expanded: first sign-in, handing in work,
  marking, semester checklists and getting help.
- Images: `wamarobert/classroom-jupyterhub:2.0.1` and `wamarobert/classroom-notebook:2.0.1` (the notebook's packages and
  examples are unchanged; its guides are updated).

## 2.0.0
- Per-user containers, bulk accounts with login slips or university single sign-on, course materials and
  assignment hand-in, tested example notebooks, backups.
