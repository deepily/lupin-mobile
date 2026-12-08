#!/usr/bin/env bash
#
# lupin-mobile's pre-push hook: Lupin's code-health pre-push chain, and nothing mobile-only yet.
#
# Linked as .git/hooks/pre-push by tool/install-git-hooks.sh. With LUPIN_ROOT unset or the chain
# missing, a loud line says so and the push goes through.
#
set -uo pipefail

lupin_chain="${LUPIN_ROOT:-}/src/code_health/hooks/pre-push-chain.sh"
if [ -n "${LUPIN_ROOT:-}" ] && [ -x "$lupin_chain" ]; then
    exec "$lupin_chain" "$@"
fi
echo "[mobile pre-push] SKIPPED Lupin's code-health pre-push chain: no executable $lupin_chain (set LUPIN_ROOT)" >&2
exit 0
