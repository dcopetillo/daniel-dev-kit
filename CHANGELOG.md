# Changelog

What changed in the kit, newest first. Versions follow [Semantic Versioning](https://semver.org): a
major version may need a project to change something; minor and patch versions never do.

## Unreleased

## v0.2.0

- New `kit-merge <pull request>`: merges only when the pull request is open, not a draft, free of
  conflicts, and every check on its latest commit passed, with Checks and Security among them. It
  merges exactly the commit it checked. The free stand-in for the rules a private repository on
  GitHub's free plan can't enforce.
- Template: Claude can't run `gh pr merge` (`.claude/settings.json`), and CLAUDE.md says to merge
  with `kit-merge` (projects started earlier: add `"Bash(gh pr merge:*)"` to the deny list in
  `.claude/settings.json`, and the rule to CLAUDE.md).

## v0.1.1

- Template: adding or removing a label re-runs CI, so `security-override` takes effect at once
  (projects started from v0.1.0: copy the `pull_request:` trigger from `template/.github/workflows/ci.yml`).
- Security: no more "cache will never get invalidated" warning on projects without Python.
- kit-protect: reports the features a free plan doesn't offer on a private repository (rulesets,
  secret scanning, private vulnerability reports) as skipped, not failed.

## v0.1.0

The first release.

- Reusable workflows: Checks (Node or Python, found on its own), Security (gitleaks, osv-scanner,
  Semgrep, with a gate and an override label that never passes a secret), AI review (Claude through
  anthropics/claude-code-action, read-only, posted by a separate job), Deploy (from main, through an
  environment).
- A project template: CI callers, the AI review request split, Dependabot, pre-commit and pre-push
  secret scans, CLAUDE.md, a local reviewer agent, Claude permissions, SECURITY.md, CHANGELOG.md,
  decisions, scanner settings.
- Scripts: kit-new, kit-adopt, kit-protect, kit-check, kit-hooks, kit-tools, kit-release,
  kit-clean-room.
- Self-test: actionlint, zizmor, shellcheck, end-to-end script tests, the workflows run on a sample
  project.
