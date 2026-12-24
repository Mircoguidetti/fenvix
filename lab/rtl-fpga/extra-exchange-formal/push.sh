#!/bin/bash
# Commit and push of this work only: our two folders, a look for keys in the diff, never --force. Usage: push.sh "message"
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
B=claude/extra-exchange-formal
[ "$(git branch --show-current)" = "$B" ] || { echo "wrong branch"; exit 1; }
git add lab/rtl-fpga/extra-exchange-formal docs/rtl-fpga/extra-exchange-formal
if git diff --cached | grep -v noreply@ | grep -nE 'AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{20}|github_pat_|sk-[A-Za-z0-9-]{20}|BEGIN [A-Z ]*PRIVATE KEY|xox[bp]-|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.(com|it|net|org)'; then echo "looks like a key or an address: stop"; exit 1; fi
git diff --cached --quiet || git commit -qm "$1

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_019uqWp76CDKuPf9coh3gzzV"
git push -q -u origin "$B"; git log --oneline | head -1
