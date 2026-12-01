# Origins: what's mine, and what's off-limits

## Where the ideas come from

I learned to work this way on a professional team: pull requests with required checks, pinned
dependencies, scanners in CI, agents with narrow permissions. Every one of those practices is
public, standard and documented by others; LEARNING.md names a public source for each. What I took
away is knowledge and habit, not material.

## What this kit does not contain

- No code, configuration, prompts or text from any employer or client, copied or adapted.
- No names, hosts, accounts, infrastructure or internal processes of any employer or client.
- No secrets of any kind.

Everything here was written from scratch for this kit, for my own projects, built on
public tools: GitHub Actions, Anthropic's claude-code-action, gitleaks, osv-scanner, Semgrep,
actionlint, zizmor and Dependabot, each used as its own documentation describes.

## Where it deliberately differs

Built for one person and for public tools, not a team's infrastructure:

- One central kit of reusable workflows that every project pins, instead of copies to keep in step.
- Scanner findings are accepted with each tool's own mechanism (a reason and an end date in
  `osv-scanner.toml`, exact values in `.gitleaks.toml`, Semgrep's baseline), not a custom tool.
- The AI reviewer runs on GitHub's runners through Anthropic's published action, with a structured
  answer posted by a job that never runs the model.
- Secrets can never be overridden by a label.
- The same reviewer instructions serve the local agent and the CI reviewer.

## How it stays clean

`bin/kit-clean-room` runs before every commit to this kit (`.githooks/pre-commit`). It searches every
tracked file and commit message for words from a private list (employer and client names, hosts,
account numbers) and stops the commit if one appears. The list lives outside this repository, so
publishing the kit never publishes it. Run it on any personal repository:
`bin/kit-clean-room <folder>`.
