#!/bin/bash
# Install lupin-mobile's git hooks the standard way: Lupin's installer, our chain folder.
#
#   tool/install-git-hooks.sh              install (run in the main checkout, not a worktree)
#   tool/install-git-hooks.sh --replace    also move a hook that is in the way to <name>.bak-<epoch>
#   tool/install-git-hooks.sh --uninstall  remove the two links
#
# It unsets core.hooksPath, so git reads .git/hooks (shared by every worktree), where the branch
# guard (reference-transaction) lives. Then $LUPIN_ROOT/src/scripts/install-git-hooks.sh links
#   .git/hooks/pre-commit -> tool/hooks/pre-commit-chain.sh  (Lupin's code-health gate + tool/pre_commit_gate.py)
#   .git/hooks/pre-push   -> tool/hooks/pre-push-chain.sh    (Lupin's code-health pre-push chain)
# Exit codes are the installer's: 0 linked, 1 something in the way, 2 could not run.
set -eu
ROOT="$( git rev-parse --show-toplevel )"
cd "$ROOT"
# The hooks folder and core.hooksPath are shared by every worktree, so only the main checkout changes them.
if [ "$( git rev-parse --absolute-git-dir )" != "$( cd "$( git rev-parse --git-common-dir )" && pwd )" ]; then
    echo "install-git-hooks: REFUSED — this is a linked worktree; run it in the main checkout. Nothing was changed." >&2
    exit 2
fi
if [ "${1:-}" = "--uninstall" ]; then
    hooks="$( git rev-parse --git-path hooks )"
    for name in pre-commit pre-push; do
        [ -L "$hooks/$name" ] && rm "$hooks/$name" && echo "$name: link removed"
    done
    exit 0
fi
: "${LUPIN_ROOT:?LUPIN_ROOT not set — export LUPIN_ROOT=/path/to/lupin}"
chmod +x tool/hooks/pre-commit-chain.sh tool/hooks/pre-push-chain.sh tool/pre_commit_gate.py
git config --unset core.hooksPath || true
"$LUPIN_ROOT/src/scripts/install-git-hooks.sh" --target "$ROOT" --chain-dir "$ROOT/tool/hooks" "$@"
echo "swept directories the mobile gate analyzes:"
python3 tool/pre_commit_gate.py --list | sed 's/^/  /'
