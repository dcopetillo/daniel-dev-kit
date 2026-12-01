# Decisions

Decisions worth remembering, newest first: what was decided, why, what else was considered, and
whether it can be undone. Short is fine. A future you (or an agent) reads this before changing
something that looks odd.

## @@DATE@@: Started from daniel-dev-kit

- **Decided:** CI, security checks, AI review and repository rules come from daniel-dev-kit
  @@KIT_VERSION@@.
- **Why:** the same professional workflow on every personal project, maintained in one place.
- **Undo:** remove `.github/workflows/` and the kit's files; nothing else depends on it.
