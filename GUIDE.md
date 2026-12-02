# The guide: how a change gets from your head to the live site

Plain steps, in order. Each command says what it does. LEARNING.md explains *why* each step exists.

## The whole picture

```mermaid
flowchart LR
  A[Branch] --> B[Commit]
  B -- "hook: secret scan" --> C[kit-check]
  C --> D[Push]
  D -- "hook: secret scan" --> E[Pull request]
  E --> F{{"Checks + Security<br/>(required)"}}
  E -. "label ai-review" .-> G[AI review comment]
  F --> H[You try it]
  G --> H
  H --> I[Squash merge]
  I --> J[main]
  J --> K[Deploy]
  J -. "every Monday" .-> L[Security re-check]
```

Nothing reaches `main` except through a pull request whose checks passed, and you are always the
one who merges.

## Once per Mac

1. **Get the kit.** It lives in your personal workspace, listed in `repos.txt`, so
   `~/Documents/Personal/setup.sh` clones it on a new Mac. By hand:

   ```bash
   git clone git@github.com:dcopetillo/daniel-dev-kit.git ~/Documents/Personal/daniel-dev-kit
   ```

2. **Install the scanners** (gitleaks and osv-scanner, checksums checked; Semgrep runs through uv):

   ```bash
   ~/Documents/Personal/daniel-dev-kit/bin/kit-tools
   ```

3. **Optional: type `kit-new` instead of the full path.** This adds the kit's `bin/` to your
   shell's search path in `~/.zshrc`, then reloads it:

   ```bash
   echo 'export PATH="$HOME/Documents/Personal/daniel-dev-kit/bin:$PATH"' >> ~/.zshrc && source ~/.zshrc
   ```

4. **Turn on the hooks in the kit itself** (the kit checks its own commits too):

   ```bash
   ~/Documents/Personal/daniel-dev-kit/bin/kit-hooks ~/Documents/Personal/daniel-dev-kit
   ```

## Starting a new project

```bash
kit-new portfolio-site --github
```

That makes `~/Documents/Personal/portfolio-site`, starts git, adds the kit's files, makes the first
commit, creates a **private** GitHub repository, pushes, and applies the repository rules. Add
`--public` for a public one. Leave out `--github` to stay local for now.

Then open `CLAUDE.md` in the new folder and fill in what the project is and how to run it: every
Claude session there reads it first.

## Bringing in a project you already have

```bash
kit-adopt ~/path/to/project
```

It adds only the files the project doesn't have and lists the ones it kept, so nothing of yours is
overwritten. Commit the result on a branch and open a pull request: the first CI run shows what the
checks think of the project as it is. Once it's on GitHub, `kit-protect <owner>/<repo>`.

## Every change, every time

1. **Start a branch** from an up-to-date main. One branch per change, named for what it does:

   ```bash
   git switch main && git pull && git switch -c add-contact-form
   ```

2. **Work and commit.** Each commit is scanned for secrets first; a key stops the commit before it
   enters the history.

3. **Check before pushing.** The same checks CI runs, on your Mac, in a minute or two
   (`--fast` skips Semgrep and the build):

   ```bash
   kit-check
   ```

4. **Push and open the pull request.** `--fill` uses your commits for the title and description;
   edit them to say what changed and why:

   ```bash
   git push -u origin HEAD && gh pr create --fill
   ```

5. **Wait for green.** **Checks** and **Security** run on the pull request. Click a red one to see
   which step failed ("When a check fails", below).

6. **Ask for a review, if you want one.** Add the label `ai-review` (on the pull request's page, or
   `gh pr edit --add-label ai-review`). Claude reads the change and comments in a few minutes. It's
   a second pair of eyes, not a verdict: you decide.

7. **Try it yourself.** Locally, or on your host's preview link if it makes one.

8. **Merge.** `kit-merge` merges only if every check is green, and refuses (saying why) if one
   failed, is still running, or never ran. Squash merge makes the whole pull request one commit on
   main, and the branch is deleted:

   ```bash
   kit-merge 12          # 12 is the pull request's number; --check only says whether it could
   ```

9. **Back to main**: `git switch main && git pull`.

## When a check fails

| Check | What it means | What to do |
|---|---|---|
| Checks: lint | The linter found a mistake or a style break | Run `npm run lint` locally; most linters fix with `--fix` |
| Checks: typecheck | A type doesn't fit | Run `npm run typecheck`; read the first error first |
| Checks: test | A test failed | Run `npm test`; the failing test's name says what broke |
| Checks: "No lockfile" | CI can't install exactly what you tested | `npm install`, commit `package-lock.json` |
| Security: secrets | Something shaped like a key is in a commit | **Real:** revoke it at the service *now* (it's in the history), then remove it. **Made up:** allow that exact value in `.gitleaks.toml` with a reason |
| Security: dependencies | A package you use has a known vulnerability | Update it (`npm update <name>`, or `npm audit fix`). If there's no fix and it can't reach users, accept it in `osv-scanner.toml` with a reason and a date to look again |
| Security: code | Semgrep found a risky pattern this pull request adds | Read its message: it names the rule and the line. Fix it, or if it's wrong, add `// nosemgrep: <rule-id>` with a comment why |

The label `security-override` lets a dependency or code finding through when you've decided it's
acceptable; the run still shows it. It never lets a secret through.

## Turning on the AI reviewer

The reviewer needs one secret in the repository. Pick one:

- **Your Claude subscription:** run `claude setup-token` in a terminal, copy the token it prints,
  and save it as the secret `CLAUDE_CODE_OAUTH_TOKEN`.
- **An API key** (pay per use): create one at console.anthropic.com, ideally in a workspace with a
  monthly spend limit, and save it as `ANTHROPIC_API_KEY`.

Save it with this command, which asks for the value without showing it:

```bash
gh secret set CLAUDE_CODE_OAUTH_TOKEN --repo dcopetillo/<project>
```

Optional repository variables (Settings → Secrets and variables → Actions → Variables):
`AI_REVIEW_MODEL` (default `sonnet`; `opus` for harder reviews) and `AI_REVIEW_MAX_TURNS`
(default 30, a cap on time and cost).

What the reviewer looks for is in the project's `.github/ai-review/prompt.md`. Edit it like any
other file, in a pull request: the reviewer always uses main's copy. Locally, ask Claude Code to
"use the reviewer agent": it follows the same instructions.

## Deploying

Two ways; pick per project.

- **Your host deploys from GitHub** (Netlify, Vercel, Cloudflare Pages, GitHub Pages…). Connect the
  repository in the host's dashboard, deploy `main` to production, and let it make preview links
  for pull requests. Nothing to add here. Because main only changes through checked pull requests,
  only checked code is deployed.
- **CI deploys** (for hosts that deploy by command, like Fly.io or a `wrangler deploy`):
  1. In `package.json`, add a `deploy` script that runs your host's command.
  2. Settings → Environments → New environment `production`. Add the host's token there as the
     secret `DEPLOY_TOKEN` (only the deploy job can read it). Under "Deployment branches", allow
     only `main`. Tick "Required reviewers" and add yourself if you want to approve each deploy.
  3. Set the repository variable `DEPLOY_COMMAND` to `npm run deploy` (and `DEPLOY_URL` to the
     site's address, if you like).

  From then on, every merge to main deploys after Checks and Security pass.

## The repository rules

`kit-protect` sets them (it runs by itself with `kit-new --github`):

- main changes only through pull requests, with **Checks** and **Security** passing and every
  review conversation resolved; no force-pushes, no deleting main
- squash merges only; branches deleted after merging
- the CI token can only read unless a job asks for more
- Dependabot alerts and security updates; secret scanning, push protection and private
  vulnerability reports where GitHub offers them

**On a free GitHub plan, a private repository can't enforce rules or secret scanning**;
`kit-protect` says which it skipped. A public repository gets them all free; GitHub Pro gets them on
private ones. Until then everything above still runs, but GitHub can't *stop* a red pull request
from being merged. Two things stand in for that lock for free:

- **`kit-merge`** merges only green pull requests. Merge with it instead of GitHub's button.
- **Claude can't use `gh pr merge`** in a project (`.claude/settings.json` denies it), so when you
  ask Claude to merge, it goes through `kit-merge`.

GitHub's own merge button still works for you, so that part stays a habit.

## Keeping projects up to date with the kit

When the kit improves: add a section to the kit's `CHANGELOG.md`, merge, then
`bin/kit-release v0.2.0`. Each project's Dependabot opens one pull request moving to it, and that
project's CI shows whether the new kit works for it. Merge when green.

Template files (CLAUDE.md, the hooks, the PR template…) are copies, so a template change reaches new
projects only. To bring one into an existing project, compare the file with `template/` and copy
what you want (Claude can do the comparing).

## On the other Mac

After `~/Documents/Personal/setup.sh` clones a project, run `kit-hooks <folder>` once in it: git
doesn't carry the hooks setting across clones.

## Working with Claude on a kit project

- Claude reads the project's `CLAUDE.md` first: the rules there bind it as they bind you.
- `.claude/settings.json` stops Claude from reading `.env` files, force-pushing or pushing to main,
  and makes it ask before changing CI, hooks or scanner settings.
- "Use the reviewer agent" runs the same review the pull request gets, before you push.
