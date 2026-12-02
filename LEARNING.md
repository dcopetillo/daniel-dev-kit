# Learning: why each piece is there

Each practice in the kit, in plain words: what it is, the problem it solves, how the kit does it, and
a public source to read more. They're roughly in the order they matter.

## 1. main only changes through a reviewed pull request

**What:** Nobody pushes to `main`. Every change is a branch, then a pull request, then a merge.

**Why:** main is what's live, or about to be. A pull request is the one place where a change is
seen whole, checked by machines and looked at by a person before it lands. It's also the record of
*why* something changed, found later from `git blame`.

**Here:** the ruleset from `kit-protect`; squash merges, so main reads as one line per change.
Reading: GitHub Docs, "About rulesets" and "About pull requests".

## 2. Required checks: the machine says no before a person has to

**What:** Automated checks run on every pull request, and the merge button stays disabled until they
pass.

**Why:** people forget to run the tests; machines don't. A check that isn't *required* gets skipped
on the busy day it matters.

**Here:** **Checks** (lint, types, tests, build) and **Security** are required on main. Where
GitHub can't enforce that (a private repository on the free plan), `kit-merge` refuses to merge
anything that isn't green.
Reading: GitHub Docs, "About protected branches: require status checks".

## 3. Reproducible installs: the lockfile is the truth

**What:** CI installs exactly what's in the committed lockfile (`npm ci`, `uv sync --locked`), never
"whatever's newest".

**Why:** "works on my machine" usually means two machines have different versions. A lockfile makes
your Mac, CI and production run the same code, and makes a dependency change visible in a pull
request.

**Here:** `checks.yml` refuses a project without a lockfile and installs only from it.

## 4. Pin every third-party action to a commit

**What:** `uses: actions/checkout@3d3c42e5…  # v7.0.1`, not `@v7`.

**Why:** a tag like `v7` can be moved by whoever controls that repository, or whoever breaks into it.
In March 2025 the popular `tj-actions/changed-files` action was compromised and its tags re-pointed
at code that printed CI secrets into public logs; workflows pinned to a commit were unaffected. A
commit hash can't be moved. The comment keeps it readable, and Dependabot updates both together.

**Here:** every action in the kit is pinned; `tests/run.sh` fails if one isn't. Projects pin the
kit itself the same way. Reading: GitHub Docs, "Security hardening for GitHub Actions: using
third-party actions"; OpenSSF Scorecard, "Pinned-Dependencies".

## 5. Least privilege: every credential can do as little as possible

**What:** each job gets only the permissions it needs, and the default is read-only.

**Why:** when something goes wrong (a bad dependency, a tricked agent) the damage is limited to what
that job's credentials could do. A test job that can't push can't push malware.

**Here:** `permissions: contents: read` at the top of every workflow; a job that needs more says so,
with a comment saying why; `kit-protect` makes read-only the repository default. Reading: GitHub
Docs, "Automatic token authentication: permissions for the GITHUB_TOKEN".

## 6. Never run untrusted code next to secrets ("pwn requests")

**What:** a workflow that holds secrets never runs code from a pull request.

**Why:** on `pull_request`, GitHub runs the pull request's *own* copy of a workflow, so a branch can
change what the workflow does. If that workflow had a key, the branch could take it. Workflows
triggered by `workflow_run` run main's copy instead, so they can hold a key safely, as long as they
treat the pull request's files as something to read, never to run.

**Here:** the AI review is split in two: `ai-review-request.yml` (no secrets, just an echo) and
`ai-review.yml` (main's copy, holds the key, checks the pull request out into `pr-head/` and never runs
it). Reading: GitHub Security Lab, "Keeping your GitHub Actions and workflows secure: preventing pwn
requests"; anthropics/claude-code-action, `docs/security.md`.

## 7. Secrets never enter git, and three nets catch them if they try

**What:** keys live in `.env` (ignored by git) and in GitHub's encrypted secrets. A scanner checks
every commit, every push, and CI.

**Why:** a secret in git history is published to everyone who can ever clone the repository, even
after you delete the file. The only fix is to revoke the key. Catching it before the commit is
cheaper than any cleanup.

**Here:** gitleaks in the pre-commit hook, again in the pre-push hook, again in CI (`security.yml`);
GitHub's push protection where available. The override label never passes a secret. Reading:
gitleaks README; OWASP Cheat Sheet, "Secrets Management".

## 8. Downloads are checked against their published checksum

**What:** the kit downloads each scanner at a pinned version and verifies it against the SHA-256
hash published alongside that release before running it.

**Why:** the same reason as pinning actions: a download could be swapped. A checksum mismatch stops
the job instead of running something unknown.

**Here:** `security.yml`, `self-test.yml`, `bin/kit-tools`; `tests/run.sh` checks CI and your Mac
use the same versions.

## 9. Known-vulnerable dependencies: find them, fix them, or accept them on purpose

**What:** osv-scanner compares every lockfile with the OSV database of published vulnerabilities.

**Why:** most of the code you ship is other people's. When a flaw is published in a package you use,
attackers read the same advisory you do. Weekly re-checks matter because a new advisory can make
yesterday's unchanged code vulnerable.

**Here:** on every pull request, on main, and every Monday. Accepting a finding needs its id, a
reason and an `ignoreUntil` date in `osv-scanner.toml`, so nothing stays accepted forever by
accident. Reading: osv.dev; osv-scanner docs, "Configuration".

## 10. Static analysis that only blames new code

**What:** Semgrep reads the code for risky patterns (injection, unsafe HTML, weak crypto…).

**Why:** a scanner that fails on every old finding gets turned off. Counting only what a pull
request *adds* (a "baseline") keeps the bar rising without blocking work on old debt.

**Here:** errors only, `--baseline-commit` on pull requests. Reading: OWASP Top 10; Semgrep docs,
"Diff-aware scanning".

## 11. Dependencies move on a schedule, in one pull request

**What:** Dependabot proposes updates: actions monthly in one grouped pull request, a week after
release; npm/uv for security fixes only.

**Why:** small regular updates are easy to check; a year of skipped updates is a project. The
seven-day cooldown gives the community time to spot a broken or malicious release before it reaches you. Grouping keeps it to one pull
request to review, whose CI proves the update works.

**Here:** `template/.github/dependabot.yml`. Reading: GitHub Docs, "Dependabot options reference".

## 12. Deploy from main, with the deploy's keys locked in an environment

**What:** only main deploys, only after the checks pass, and the deploy token lives in a GitHub
environment that only the deploy job can read.

**Why:** a deploy token is often the most powerful credential a project has. Keeping it out of every
other job means a compromised test can't deploy. Approving each deploy is one checkbox away.

**Here:** `deploy.yml` and GUIDE.md, "Deploying". Reading: GitHub Docs, "Managing environments for
deployment".

## 13. Agents are colleagues with a job description and no master key

**What:** an AI agent gets written instructions in the repository, only the tools its job needs, a
limit on time and cost, and a person who decides what it produces.

**Why:** an agent reads text it didn't write (pull requests, issues, web pages), and that text can
try to steer it ("prompt injection"). Limits on what it *can* do matter more than instructions on
what it *should* do.

**Here:** agents/PRINCIPLES.md; the AI reviewer (read-only tools, structured output, a separate job
posts it); the local `reviewer` agent; `.claude/settings.json`. Reading: OWASP Top 10 for LLM
Applications, "LLM01: Prompt Injection".

## 14. Write decisions down

**What:** a short entry per decision: what, why, what else was considered, can it be undone.

**Why:** the code shows *what*; only a note shows *why*. Six months on, the odd-looking choice is
either protected or safely changed because someone wrote down the reason. Agents read it too.

**Here:** `docs/decisions.md` in every project and in the kit. Reading: Michael Nygard, "Documenting
Architecture Decisions".

## 15. Say how to report a problem, and what changed

**What:** `SECURITY.md` says how to report a vulnerability privately; `CHANGELOG.md` says what
changed for the people who use it, with semantic versions.

**Why:** a reporter with no private channel opens a public issue. A changelog is how users (and you,
later) know whether an update is safe to take.

**Reading:** GitHub Docs, "Adding a security policy"; keepachangelog.com; semver.org.

## Next levels (not in the kit yet)

- **A coverage ratchet:** test coverage may never go down, and changed lines need tests.
- **Accessibility checks in CI:** axe-core run against each page in a real browser.
- **Preview deploys per pull request** for hosts without a GitHub integration.
- **Signed commits and releases**, and build provenance (SLSA) for anything others install.
- **Scheduled agents:** a weekly agent that reads the security report and opens a fix pull request.
