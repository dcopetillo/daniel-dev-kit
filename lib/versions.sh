# shellcheck shell=bash
# The scanner versions bin/kit-tools installs and bin/kit-check runs, with the SHA-256 hash that
# was published with each release. .github/workflows/security.yml pins the same versions for CI;
# tests/run.sh fails if they disagree, so local checks and CI never drift apart.
# shellcheck disable=SC2034  # read by the scripts that source this file

GITLEAKS_VERSION=8.30.1
GITLEAKS_SHA256_darwin_arm64=b40ab0ae55c505963e365f271a8d3846efbc170aa17f2607f13df610a9aeb6a5
GITLEAKS_SHA256_darwin_x64=dfe101a4db2255fc85120ac7f3d25e4342c3c20cf749f2c20a18081af1952709
GITLEAKS_SHA256_linux_x64=551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb

OSV_VERSION=2.7.1
OSV_SHA256_darwin_arm64=b22c02877a811c8f78956e8643efa554932b7378f590d13f8e97d4e9448a29f3
OSV_SHA256_darwin_amd64=b8420d5485ba792626315f1bf9a5a2046e971d38eea75bf9090c38852dbc3b1b
OSV_SHA256_linux_amd64=fb7dab19a8bd9bbe5c3189f09d4b7ee1820c9553a23bac202648a56efd2f6ee8

SEMGREP_VERSION=1.187.0

# The names GitHub gives the two required checks: "<job in the project's ci.yml> / <job in the kit's
# reusable workflow>". bin/kit-protect requires these on main.
CHECK_CONTEXT_CHECKS="Checks / Lint, types, tests, build"
CHECK_CONTEXT_SECURITY="Security / Secrets, dependencies, code"
