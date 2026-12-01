# daniel-dev-kit

Daniel's workflow kit for personal projects: reusable GitHub Actions workflows, a project template
and the scripts that apply them. README.md is the map; GUIDE.md the how-to; LEARNING.md the why.

## Rules for working on the kit

- **Nothing from an employer or client, ever** (ORIGINS.md). Write from public documentation and
  first principles; never copy or paraphrase files from other repositories on this Mac. The
  pre-commit hook runs `bin/kit-clean-room`; never bypass it.
- **Every change goes through a pull request** whose Self-test is green. Releases only with
  `bin/kit-release`, after a CHANGELOG entry.
- **Pin everything**: actions by full commit with `# vX.Y.Z`, scanners by version and sha256 (in both
  `.github/workflows/security.yml` and `lib/versions.sh`; `tests/run.sh` checks they match).
- **Scripts run on macOS's bash 3.2**: no mapfile, associative arrays or `${var,,}`. shellcheck-clean.
- **Least privilege** in every workflow: `permissions` at the top, read-only; each extra permission
  on its job with a comment saying why.
- **Plain language** in docs, messages and comments: Daniel is a designer learning the developer
  process. Every error says what to do next.
- **A design decision** goes in `docs/decisions.md`.

## Checking a change

- `bash tests/run.sh`: the scripts, end to end, on throwaway repositories.
- actionlint, zizmor and shellcheck, as `.github/workflows/self-test.yml` runs them.
