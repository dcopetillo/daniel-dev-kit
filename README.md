# daniel-dev-kit

My workflow for personal projects: the checks, CI/CD, AI review and repository rules every project
of mine starts with, kept in one place so they get better everywhere at once.

It's built on practices professional teams use (reviewed pull requests, required checks, pinned
dependencies, least-privilege credentials, secret scanning, agents that can't hurt you) and sized
for one person shipping side projects. Everything here is written from scratch. **ORIGINS.md** says
where the ideas come from and how the kit stays free of anyone else's material.

## Start here

| If you want to… | Read |
|---|---|
| Use it: start a project, open a pull request, deploy | [GUIDE.md](GUIDE.md) |
| Understand why each piece is there | [LEARNING.md](LEARNING.md) |
| Build an agent the safe way | [agents/PRINCIPLES.md](agents/PRINCIPLES.md) |
| Know what's original, and what's off-limits | [ORIGINS.md](ORIGINS.md) |

## The short version

```bash
bin/kit-new my-site --github      # a new project: folder, git, CI, rules, GitHub repo
bin/kit-adopt ~/path/to/project   # the same for a project that already exists
bin/kit-check                     # before pushing: what CI will run, on your Mac
bin/kit-merge 12                  # merge pull request 12, only if it's green
```

Then work on a branch, open a pull request, let **Checks** and **Security** go green, add the
`ai-review` label if you'd like a second pair of eyes, and merge with `kit-merge`.

## What's in it

| Path | What |
|---|---|
| `.github/workflows/checks.yml` | Reusable: lint, typecheck, test, build (Node or Python, found on its own) |
| `.github/workflows/security.yml` | Reusable: secrets (gitleaks), vulnerable dependencies (osv-scanner), code (Semgrep) |
| `.github/workflows/ai-review.yml` | Reusable: Claude reviews a pull request with read-only tools; a separate job posts it |
| `.github/workflows/deploy.yml` | Reusable: deploy from main, after the checks, through a GitHub environment |
| `.github/workflows/self-test.yml` | The kit's own CI: lints every workflow and script, runs the tests, dogfoods the workflows |
| `template/` | What a project gets: callers for the workflows, Dependabot, hooks, CLAUDE.md, SECURITY.md… |
| `bin/` | `kit-new`, `kit-adopt`, `kit-protect`, `kit-check`, `kit-merge`, `kit-hooks`, `kit-tools`, `kit-release`, `kit-clean-room` |
| `lib/` | Shared shell code and the pinned scanner versions |
| `tests/` | End-to-end tests of the scripts, and the sample project CI runs on |
| `docs/decisions.md` | Why the kit is built the way it is |

## Versions

Projects pin the kit's workflows to a release (`vX.Y.Z`) by commit. A new release is
`bin/kit-release vX.Y.Z` after a CHANGELOG entry; each project's Dependabot then proposes it, and
that project's own CI proves it works before it's merged.

MIT licensed (LICENSE).
