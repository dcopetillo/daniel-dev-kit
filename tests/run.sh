#!/usr/bin/env bash
# The kit's end-to-end tests: each script run for real on throwaway repositories in a temp folder.
# Needs git, node and network (kit-tools downloads the scanners once). Run: bash tests/run.sh
set -uo pipefail
KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
export KIT_VERSION=v0.0.0-test KIT_SHA=0123456789abcdef0123456789abcdef01234567
export GIT_AUTHOR_NAME=kit-test GIT_AUTHOR_EMAIL=kit-test@example.invalid
export GIT_COMMITTER_NAME=kit-test GIT_COMMITTER_EMAIL=kit-test@example.invalid
passed=0 failed=0

check() { # <description> <command...>
  local what="$1"; shift
  if "$@" > "$TMP/last.log" 2>&1; then
    passed=$((passed + 1)); printf '  ok    %s\n' "$what"
  else
    failed=$((failed + 1)); printf '  FAIL  %s\n' "$what"; sed 's/^/        /' "$TMP/last.log" | tail -15
  fi
}
fails() { ! "$@"; }
new_repo() { mkdir -p "$1" && git -C "$1" init -q -b main; }
# A made-up GitHub token, built when the test runs, so no secret-shaped value sits in this file.
fake_token() { printf 'ghp_%s' "$(LC_ALL=C tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 36)"; }

echo "== Pins"
# shellcheck source=lib/versions.sh
. "$KIT/lib/versions.sh"
sec="$KIT/.github/workflows/security.yml"
check "security.yml and lib/versions.sh pin the same gitleaks" grep -q "GITLEAKS_VERSION: $GITLEAKS_VERSION$" "$sec"
check "... and its checksum" grep -q "GITLEAKS_SHA256: $GITLEAKS_SHA256_linux_x64$" "$sec"
check "... the same osv-scanner" grep -q "OSV_VERSION: $OSV_VERSION$" "$sec"
check "... and its checksum" grep -q "OSV_SHA256: $OSV_SHA256_linux_amd64$" "$sec"
check "... the same Semgrep" grep -q "SEMGREP_VERSION: $SEMGREP_VERSION$" "$sec"
unpinned() { grep -hE '^\s*-?\s*uses:' "$KIT"/.github/workflows/*.yml | grep -vE 'uses: \./' | grep -vE '@[0-9a-f]{40} # v[0-9]'; }
check "every third-party action is pinned to a commit, with its version noted" fails unpinned

echo "== kit-adopt"
app="$TMP/my-app"
new_repo "$app"
cp "$KIT/tests/fixtures/node-app/package.json" "$KIT/tests/fixtures/node-app/package-lock.json" "$app/"
echo "# My own rules" > "$app/CLAUDE.md"
check "adopts into a Node project" "$KIT/bin/kit-adopt" "$app"
check "adds CI" test -f "$app/.github/workflows/ci.yml"
check "adds the AI reviewer and its request" test -f "$app/.github/workflows/ai-review.yml" -a -f "$app/.github/workflows/ai-review-request.yml"
check "fills in every placeholder" fails grep -rl '@@' "$app" --exclude-dir=.git
check "pins the kit by commit, with the version" grep -q "daniel-dev-kit/.github/workflows/checks.yml@$KIT_SHA # $KIT_VERSION" "$app/.github/workflows/ci.yml"
check "Dependabot watches npm for a Node project" grep -q 'package-ecosystem: npm' "$app/.github/dependabot.yml"
check "keeps a file the project already had" grep -qx '# My own rules' "$app/CLAUDE.md"
check "hooks are on" test "$(git -C "$app" config core.hooksPath)" = .githooks
check ".gitignore keeps .env out" grep -qxF .env "$app/.gitignore"
"$KIT/bin/kit-adopt" "$app" > /dev/null 2>&1
check "running it again changes nothing" test "$(grep -cxF .env "$app/.gitignore")" = 1
bare="$TMP/plain-site"
new_repo "$bare"
"$KIT/bin/kit-adopt" "$bare" > /dev/null 2>&1
check "no npm or uv block for a project with neither" fails grep -qE 'package-ecosystem: (npm|uv)' "$bare/.github/dependabot.yml"
check "the result is valid YAML" node -e '
  const fs = require("fs"); const t = fs.readFileSync(process.argv[1], "utf8");
  if (/\t/.test(t) || !/^updates:/m.test(t)) process.exit(1)' "$bare/.github/dependabot.yml"

echo "== Hooks"
"$KIT/bin/kit-tools" > "$TMP/tools.log" 2>&1 || { cat "$TMP/tools.log"; echo "kit-tools failed"; exit 1; }
git -C "$app" add -A
check "a clean commit goes through" git -C "$app" commit -q -m "Start"
printf 'export const token = "%s";\n' "$(fake_token)" > "$app/src-config.js"
git -C "$app" add src-config.js
check "a commit holding a token is stopped" fails git -C "$app" commit -q -m "Add config"
git -C "$app" reset -q
rm "$app/src-config.js"
remote="$TMP/remote.git"
git init -q --bare "$remote"
git -C "$app" remote add origin "$remote"
check "a clean push goes through" git -C "$app" push -q origin main
printf 'token=%s\n' "$(fake_token)" > "$app/leak.txt"
git -C "$app" add leak.txt
git -C "$app" -c core.hooksPath=/dev/null commit -q -m "Sneak past the commit hook"
check "a push carrying a token is stopped" fails git -C "$app" push -q origin main

echo "== kit-clean-room"
room="$TMP/room"
new_repo "$room"
printf '# words that must never appear\nacme-confidential\n' > "$TMP/denylist.txt"
echo "nothing to see" > "$room/a.txt"
git -C "$room" add a.txt && git -C "$room" -c core.hooksPath=/dev/null commit -q -m "First"
check "passes a clean repository" env KIT_DENYLIST="$TMP/denylist.txt" "$KIT/bin/kit-clean-room" "$room"
echo "from the ACME-Confidential handbook" > "$room/b.txt"
git -C "$room" add b.txt
check "finds a denylisted word in a file, whatever its case" fails env KIT_DENYLIST="$TMP/denylist.txt" "$KIT/bin/kit-clean-room" "$room"
git -C "$room" rm -q --cached b.txt && rm "$room/b.txt"
git -C "$room" -c core.hooksPath=/dev/null commit -q --allow-empty -m "Notes" -m "copied from acme-confidential"
check "finds one in a commit message" fails env KIT_DENYLIST="$TMP/denylist.txt" "$KIT/bin/kit-clean-room" "$room"

echo "== kit-new"
check "starts a project with its first commit" "$KIT/bin/kit-new" sample-site --dir "$TMP"
check "on main, with the kit's files" test "$(git -C "$TMP/sample-site" branch --show-current)" = main -a -f "$TMP/sample-site/.github/workflows/ci.yml"
check "refuses a name with spaces or capitals" fails "$KIT/bin/kit-new" "My Site" --dir "$TMP"

echo "== kit-check"
fx="$TMP/fixture"
cp -R "$KIT/tests/fixtures/node-app" "$fx"
new_repo "$fx"
git -C "$fx" add -A && git -C "$fx" -c core.hooksPath=/dev/null commit -q -m "Fixture"
check "passes the sample project (--fast)" "$KIT/bin/kit-check" "$fx" --fast
echo 'export function broken( {' > "$fx/src/greet.js"
check "fails when the lint fails" fails "$KIT/bin/kit-check" "$fx" --fast

echo "== kit-merge"
# A stand-in for the GitHub CLI: `gh pr view` answers from a JSON file through the real jq (so
# kit-merge's own query is what's tested), and `gh pr merge` only writes down how it was called.
fake="$TMP/fake-bin"
mkdir -p "$fake"
cat > "$fake/gh" <<'EOF'
#!/usr/bin/env bash
case "$1 $2" in
  "pr view")
    while [ $# -gt 0 ]; do [ "$1" = --jq ] && { jq -r "$2" "$FAKE_PR"; exit; }; shift; done; exit 1 ;;
  "pr merge") echo "$*" >> "$FAKE_MERGES" ;;
  *) exit 1 ;;
esac
EOF
chmod +x "$fake/gh"
export FAKE_PR="$TMP/pr.json" FAKE_MERGES="$TMP/merges.log"
sha=89abcdef0123456789abcdef0123456789abcdef
pr_json() { # <draft> <checks as JSON objects, comma-separated>
  printf '{"state":"OPEN","isDraft":%s,"mergeable":"MERGEABLE","headRefOid":"%s","title":"A change","statusCheckRollup":[%s]}\n' \
    "$1" "$sha" "$2" > "$FAKE_PR"
}
run() { (cd "$TMP" && PATH="$fake:$PATH" "$KIT/bin/kit-merge" "$@" --repo me/app); }
c() { printf '{"__typename":"CheckRun","name":"%s","status":"%s","conclusion":"%s"}' "$1" "$2" "$3"; }
green="$(c "$CHECK_CONTEXT_CHECKS" COMPLETED SUCCESS),$(c "$CHECK_CONTEXT_SECURITY" COMPLETED SUCCESS),$(c Deploy COMPLETED SKIPPED)"
: > "$FAKE_MERGES"
pr_json false "$green"
check "--check says a green pull request can merge" run 7 --check
check "... and merges nothing" test ! -s "$FAKE_MERGES"
check "merges a green pull request" run 7
check "... squashed, at exactly the commit it checked" grep -qe "--squash.*--match-head-commit $sha" "$FAKE_MERGES"
: > "$FAKE_MERGES"
pr_json false "$(c "$CHECK_CONTEXT_CHECKS" COMPLETED SUCCESS),$(c "$CHECK_CONTEXT_SECURITY" COMPLETED FAILURE)"
check "refuses when a check failed" fails run 7
pr_json false "$(c "$CHECK_CONTEXT_CHECKS" COMPLETED SUCCESS),$(c "$CHECK_CONTEXT_SECURITY" IN_PROGRESS '')"
check "refuses while a check is still running" fails run 7
pr_json false "$(c "$CHECK_CONTEXT_CHECKS" COMPLETED SUCCESS)"
check "refuses when Security never ran" fails run 7
pr_json false "$(c "$CHECK_CONTEXT_CHECKS" COMPLETED SKIPPED),$(c "$CHECK_CONTEXT_SECURITY" COMPLETED SUCCESS)"
check "refuses when Checks was skipped" fails run 7
pr_json false ""
check "refuses a pull request with no checks" fails run 7
pr_json true "$green"
check "refuses a draft" fails run 7
pr_json false "$green,{\"__typename\":\"StatusContext\",\"context\":\"deploy/preview\",\"state\":\"FAILURE\"}"
check "refuses when an outside status (a preview deploy) failed" fails run 7
check "... and merged nothing in any of those cases" test ! -s "$FAKE_MERGES"
pr_json false "$green"
check "takes a pull request's URL" env PATH="$fake:$PATH" "$KIT/bin/kit-merge" https://github.com/me/app/pull/7 --check

echo
echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]
