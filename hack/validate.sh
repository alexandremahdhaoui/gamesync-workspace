#!/bin/sh
# Check the workspace files stay in step with the repos on disk.
#
# A repo added to the workspace and forgotten here fails to build with a
# confusing error much later. Catch it now.
set -eu

fail=0

for f in FOLLOWUP.md; do
    [ -f "workspace/$f" ] || { echo "missing workspace/$f" >&2; fail=1; }
done

# GameSync is a single-repo workspace today (no go.work / Cargo.toml
# [workspace] / pnpm-workspace.yaml exists). Nothing cross-repo to check yet.
# When a second repo joins this workspace, add its language's workspace file
# here and a membership check like poe-wayfinder-workspace/hack/validate.sh.

[ "$fail" -eq 0 ] && echo "workspace files are consistent with the repos on disk"

exit "$fail"
