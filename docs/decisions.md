# Decisions

Why the kit is built the way it is. Newest first.

## 2026-12-01: A merge guard for private repositories

- **`kit-merge` refuses anything that isn't green, and Claude must use it.** GitHub's free plan
  can't enforce required checks on a private repository, so its merge button works on a red pull
  request. `kit-merge` checks every check on the latest commit, then merges exactly that commit
  (`--match-head-commit`). Projects' `.claude/settings.json` denies `gh pr merge`, so Claude can't
  go around it. *Rejected:* a workflow that reverts a red merge after the fact (main is broken in
  between, and a bot rewriting main is worse than a person being careful); GitHub Pro (costs money;
  still the way to get a real lock, and `kit-protect` applies it the moment a plan allows).
- **What it can't do:** stop a person using GitHub's merge button. That stays a habit.

## 2026-12-01: The kit is public

- **The kit's repository is public; projects that use it can stay private.** Dependabot couldn't
  read the kit while it was private, so it couldn't propose kit releases to projects. A public
  repository also gets rulesets, secret scanning and push protection on GitHub's free plan. Nothing
  in the kit is secret, and the clean-room check (`kit-clean-room`) runs before every commit.
  *Rejected:* staying private on a paid plan (it costs money every month for a repository with
  nothing to hide).

## 2026-12-01: The first design

- **One central kit, pinned by commit.** Projects call the kit's reusable workflows at a release's
  commit, and Dependabot proposes new releases. One fix reaches every project, and each project's
  own CI proves it before merging. *Rejected:* copying workflows into each project (they drift).
- **Each scanner's own way of accepting a finding.** `osv-scanner.toml` (reason and end date),
  `.gitleaks.toml` (exact values), Semgrep's baseline (only new findings count). *Rejected:* a
  custom findings file and gate script: more code to maintain for one person.
- **A label can override a dependency or code finding, never a secret.** A real secret must be
  revoked; a false alarm is allowed by exact value.
- **The AI reviewer is opt-in by label and split in two** (`workflow_run`, read-only model job, a
  separate posting job). Opt-in keeps cost deliberate; the split keeps the key away from pull
  request code. Default model `sonnet`, 30 turns.
- **Deploy is off until `DEPLOY_COMMAND` is set,** and runs through a GitHub environment. Most
  personal sites deploy through their host's GitHub integration instead.
- **Squash merges only.** One commit per pull request keeps main readable for a solo developer.
- **No required approvals.** A solo developer can't approve their own pull request; required checks
  and resolved conversations do the gating.
- **Hooks are versioned in `.githooks/`** and turned on per clone by `kit-hooks`, so a project's
  hooks change by pull request like anything else.
- **The clean-room denylist lives outside the repository** (in the private personal workspace), so
  the kit can go public without publishing it.
