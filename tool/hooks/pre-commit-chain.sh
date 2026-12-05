#!/usr/bin/env bash
#
# lupin-mobile's pre-commit hook: Lupin's code-health gate, then the mobile gate.
#
# tool/install-git-hooks.sh runs Lupin's standard installer with --chain-dir tool/hooks, which links
# .git/hooks/pre-commit to this file and .git/hooks/pre-push to pre-push-chain.sh beside it. The hooks
# live in .git/hooks (core.hooksPath unset), so the branch guard there runs too.
#
#   1. Lupin's code-health chain ($LUPIN_ROOT/src/code_health/hooks/pre-commit-chain.sh): Dart doc and
#      Markdown lint of the staged lines. It refuses with exit 1; any other failure is reported and
#      allowed by the chain itself. With LUPIN_ROOT unset or the chain missing, a loud line says it
#      was skipped, as the chain does when its gate gives no verdict.
#   2. The mobile gate (tool/pre_commit_gate.py in the tree being committed): doc linter, ignore
#      checker, dart analyze and the markdown gate. Blocking.
#
# Both always run, so one commit shows every finding. Escape hatch: `git commit --no-verify`.
#
set -uo pipefail

repo_root="$( git rev-parse --show-toplevel )"
status=0

lupin_chain="${LUPIN_ROOT:-}/src/code_health/hooks/pre-commit-chain.sh"
if [ -n "${LUPIN_ROOT:-}" ] && [ -x "$lupin_chain" ]; then
    "$lupin_chain" || status=1
else
    echo "[mobile pre-commit] SKIPPED Lupin's code-health gate: no executable $lupin_chain (set LUPIN_ROOT), nothing of it was enforced" >&2
fi

python3 "$repo_root/tool/pre_commit_gate.py" || status=1

exit $status
