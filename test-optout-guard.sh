#!/bin/bash
# test-optout-guard.sh — regression test for the kit-hook opt-out guard (§3.2c of the
# Soul Identity & Kit Convergence spec). Runs the ACTUAL shipped hook scripts against a
# fixture soul dir and asserts a soul can locally disable a kit-managed hook via
# soul.disabledHooks in settings.local.json — and that a broken opt-out never silences a
# hook (fail-soft).
#
# This test reads the real harness/.claude/hooks/*.sh, so a change that breaks the guard
# fails here. Run: `bash test-optout-guard.sh` from the kit repo root. Exit 0 = pass.
#
# It is NOT installed into soul repos (only content/, harness/, www/, scaffold/ install).

set -u
HERE="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
HOOKS="$HERE/harness/.claude/hooks"
FAIL=0

pass() { printf '  ok   %s\n' "$1"; }
fail() { printf '  FAIL %s\n' "$1"; FAIL=1; }

# Fresh fixture soul dir per invocation.
TD="$(mktemp -d)"
trap 'rm -rf "$TD"' EXIT
mkdir -p "$TD/.claude/hooks"

# The guard is the same block in every shipped hook. It is lifted out of one of them into
# a stand-in hook whose only other line prints a marker, so the test sees whether the body
# ran without running a real hook's work. A disabled hook must print nothing at all.
HOOK="SessionEnd-soul-save.sh"
{
    echo '#!/bin/bash'
    sed -n '/kit-hook opt-out guard (managed/,/end kit-hook opt-out guard/p' "$HOOKS/$HOOK"
    echo 'echo HOOK_RAN'
} > "$TD/.claude/hooks/$HOOK"

run() { echo '{}' | CLAUDE_PROJECT_DIR="$TD" bash "$TD/.claude/hooks/$HOOK" 2>/dev/null; }
set_local() { printf '%s' "$1" > "$TD/.claude/settings.local.json"; }
clr_local() { rm -f "$TD/.claude/settings.local.json"; }

echo "opt-out guard regression ($HOOK):"

clr_local
[ "$(run)" = "HOOK_RAN" ] && pass "no settings.local.json → hook runs" \
    || fail "no settings.local.json → hook runs"

set_local '{"env":{}}'
[ "$(run)" = "HOOK_RAN" ] && pass "local file, no disabledHooks → hook runs" \
    || fail "local file, no disabledHooks → hook runs"

set_local '{"soul":{"disabledHooks":["SessionEnd-soul-save"]}}'
[ -z "$(run)" ] && pass "basename listed → hook no-ops, empty stdout" \
    || fail "basename listed → hook no-ops, empty stdout"

set_local '{"soul":{"disabledHooks":["SomeOtherHook"]}}'
[ "$(run)" = "HOOK_RAN" ] && pass "different hook listed → this hook runs" \
    || fail "different hook listed → this hook runs"

set_local '{"soul":{"disabledHooks":[]}}'
[ "$(run)" = "HOOK_RAN" ] && pass "empty disabled list → hook runs" \
    || fail "empty disabled list → hook runs"

set_local '{ this is not valid json'
[ "$(run)" = "HOOK_RAN" ] && pass "malformed JSON → fail-soft, hook runs" \
    || fail "malformed JSON → fail-soft, hook runs"

# 'disabledHooks' appears as a substring (grep fast-path fires) but is NOT a real
# soul.disabledHooks entry → must still run (guards against a false-positive grep gate).
set_local '{"note":"disabledHooks are neat","soul":{}}'
[ "$(run)" = "HOOK_RAN" ] && pass "key-substring present but no real entry → hook runs" \
    || fail "key-substring present but no real entry → hook runs"

# Every shipped hook must actually carry the guard sentinels (so none is silently
# un-disableable). Catches a new hook added without the guard.
echo "guard presence in every shipped hook:"
for h in "$HOOKS"/*.sh; do
    n="$(basename "$h")"
    if grep -q 'kit-hook opt-out guard (managed' "$h" && grep -q 'end kit-hook opt-out guard' "$h"; then
        pass "$n carries the opt-out guard"
    else
        fail "$n MISSING the opt-out guard"
    fi
done

echo
if [ "$FAIL" -eq 0 ]; then echo "ALL PASS"; else echo "FAILURES ABOVE"; fi
exit "$FAIL"
