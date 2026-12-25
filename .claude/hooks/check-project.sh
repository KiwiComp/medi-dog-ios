#!/usr/bin/env bash
#
# Runs scripts/check-project.sh each time Claude is about to finish, as a Stop hook in
# .claude/settings.json. Exit code 2 sends Claude back to work with what is written to stderr.

set -uo pipefail

input=$(cat)

# Claude has already been sent back once. Let it finish, since it may be unable to fix the failure.
if [[ "$(jq -r '.stop_hook_active' <<< "$input")" == "true" ]]; then
    exit 0
fi

# Where Claude works now, which can be a worktree. Another project does not have the script.
root=$(git -C "$(jq -r '.cwd' <<< "$input")" rev-parse --show-toplevel) || exit 0
[[ -x "$root/scripts/check-project.sh" ]] || exit 0

if findings=$("$root/scripts/check-project.sh" 2>&1); then
    exit 0
fi

{
    echo "scripts/check-project.sh found code that breaks the project rules:"
    grep -v '^passed: ' <<< "$findings"
    echo
    echo "Fix only what your own changes in this task caused. If you were not asked to change code, or"
    echo "if the failure was there before, change nothing and tell the developer about it instead."
} >&2
exit 2
