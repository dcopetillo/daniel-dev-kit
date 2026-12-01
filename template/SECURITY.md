# Security

## Reporting a problem

Please don't open a public issue. Use GitHub's **Report a vulnerability** button on this repository's
Security tab, and say what you found, how to reproduce it and what someone could do with it. I aim to
answer within a week.

## How this project is kept safe

- Every change goes through a pull request with required checks: secrets (gitleaks), known-vulnerable
  dependencies (osv-scanner) and code patterns (Semgrep), plus a weekly re-check of main.
- Secrets live only in GitHub's encrypted secrets and in local `.env` files that git ignores; a
  pre-commit hook stops a secret before it's committed.
- Every third-party GitHub Action is pinned to an exact commit, and CI's token can only read unless a
  job needs more.
- Dependencies are installed from a committed lockfile, and security updates arrive through
  Dependabot.
