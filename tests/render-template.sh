#!/usr/bin/env bash
# render-template.sh <out dir>: the template's workflows with stand-in values filled in, so the
# linters (actionlint, zizmor) can read them as a project would have them.
set -euo pipefail
out="${1:?usage: render-template.sh <out dir>}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "$out"
for f in "$here"/template/.github/workflows/*.yml; do
  sed -e 's|@@KIT_REPO@@|example/daniel-dev-kit|g' \
      -e 's|@@KIT_SHA@@|0123456789abcdef0123456789abcdef01234567|g' \
      -e 's|@@KIT_VERSION@@|v0.0.0|g' "$f" > "$out/$(basename "$f")"
done
echo "$out"
