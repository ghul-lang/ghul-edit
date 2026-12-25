#!/usr/bin/env bash
# Runs the built editor in a real terminal, types into it, and checks the file and the terminal's settings after it.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
edit="$here/../command/out/native/edit"

work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT

fail() { echo "failed: $1" >&2; cat -v "$work/screen" >&2 || true; exit 1; }

printf 'one\ntwo\n' > "$work/file"
chmod 600 "$work/file"

# Selects the first line, copies it with Ctrl-C, pastes it twice at the end, undoes one with Ctrl-Z, saves, and quits.
{
    sleep 1
    for keys in '\033[1;2B' '\003' '\033[1;5F' '\026' '\026' '\032' '\023' '\021'; do printf "$keys"; sleep 0.2; done
    sleep 1
} | script -qec "stty rows 12 cols 50; '$edit' '$work/file'; echo \"ended with \$?\"; stty -a" "$work/screen" > /dev/null

printf 'one\ntwo\none\n' | cmp - "$work/file" || fail "the file isn't what was typed"
[[ "$(stat -c %a "$work/file")" == 600 ]] || fail "the file's permissions changed"
[[ "$(ls -A "$work" | sort | tr '\n' ' ')" == "file screen " ]] || fail "something was left beside the file"
grep -q "ended with 0" "$work/screen" || fail "the editor didn't end well"
if grep -qE -- "-(isig|icanon|echo)\b" "$work/screen"; then fail "the terminal wasn't put back"; fi

echo "passed: the editor in a real terminal"
