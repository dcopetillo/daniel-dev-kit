# @@PROJECT@@

<!-- One paragraph: what this is, who it's for, and where it runs. -->

Built with daniel-dev-kit (@@KIT_REPO@@): its GUIDE.md is the workflow, from a branch to a merged
pull request to a deploy.

## Commands

<!-- How to run it locally, and how to test it. Keep these true. -->

- Install: `npm ci`
- Run: `npm run dev`
- Check everything CI checks: `kit-check` (from the kit's bin/)

## Rules for anyone working here, people and agents

- **Work on a branch, merge by pull request.** Nothing is pushed to main directly. The owner merges.
- **Merge only with `kit-merge <number>`** (in the kit's `bin/`): it merges only a green pull
  request. `gh pr merge` is blocked for Claude here, because on a free private repository GitHub
  would merge a red one.
- **CI must be green** (Checks and Security) before merging. Don't weaken a check to get green:
  fix the cause, or say why in the pull request.
- **New behaviour gets a test.** A bug fix gets the test that would have caught it.
- **No secrets in the repository**, ever. They live in `.env` locally (ignored by git) and in the
  repository's or environment's secrets on GitHub. Never print or read `.env`.
- **`.github/`, `.githooks/`, `.gitleaks.toml`, `osv-scanner.toml` and this file** change only when
  the owner asks: they decide what is checked and who holds the keys.
- **A decision worth remembering** goes in `docs/decisions.md`: what, why, and what was rejected.
- **Accessibility is part of done** for anything a person sees (WCAG 2.2 AA).
