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
grep -aq $'\033]52;c;b25lCg==\007' "$work/screen" || fail "the terminal didn't get what was copied"
[[ "$(stat -c %a "$work/file")" == 600 ]] || fail "the file's permissions changed"
[[ "$(ls -A "$work" | sort | tr '\n' ' ')" == "file screen " ]] || fail "something was left beside the file"
grep -q "ended with 0" "$work/screen" || fail "the editor didn't end well"
if grep -qE -- "-(isig|icanon|echo)\b" "$work/screen"; then fail "the terminal wasn't put back"; fi

# A click moves the cursor, a drag selects, and the reports are stopped at the end. A report that comes in two parts is one.
printf 'one\ntwo\nthree\n' > "$work/file"
mouse() {
    sleep 0.5
    for part in '\033[<0;2;2M' '\033[<0;2;2m' 'X' '\033[<0;1' ';3M\033[<32;4;3M\033[<0;4;3m' 'Y' '\033[<65;1;1M' '\023' '\021'; do printf "$part"; sleep 0.2; done
}
mouse | script -qec "stty rows 12 cols 50; TERM=xterm '$edit' '$work/file'" "$work/screen" > /dev/null

printf 'one\ntXwo\nYee\n' | cmp - "$work/file" || fail "the mouse didn't do what it should"
[[ "$(grep -aoE $'\033\\[\\?100[0236][hl]' "$work/screen" | tr -d '\033' | tr '\n' ' ')" == "[?1000h [?1002h [?1006h [?1003h [?1003l [?1002h [?1006l [?1002l [?1000l " ]] || fail "the mouse's reports weren't started and stopped"

mouse | script -qec "stty rows 12 cols 50; TERM=xterm EDIT_MOUSE=none '$edit' '$work/file'" "$work/screen" > /dev/null
if grep -aqE $'\033\\[\\?100[0236]h' "$work/screen"; then fail "the mouse was used"; fi

# The compiler finds the mistake in a file without a project.
printf 'use default\nwrite_line("{[1].cont}")\n[1]' > "$work/file.ghul"
{
    for i in $(seq 300); do if grep -q "1 problem" "$work/screen"; then break; fi; sleep 0.2; done
    for keys in '\020' '\033[1;5F' '.' 'c' '\r' '\023' '\021'; do printf "$keys"; sleep 0.5; done
} | script -qfec "stty rows 12 cols 90; '$edit' '$work/file.ghul'" "$work/screen" > /dev/null

grep -q "member 'cont' not found" "$work/screen" || fail "the mistake wasn't shown"
tail -n 1 "$work/file.ghul" | grep -qx '\[1\].count' || fail "the name wasn't completed"

# The compiler says where each line starts, both for a new line and for one with a word that ends a block.
printf 'use default\nbad_name\n' > "$work/file.ghul"
{
    for i in $(seq 300); do if grep -q "1 problem" "$work/screen"; then break; fi; sleep 0.2; done
    printf '\033[1;5F'; sleep 0.5
    for keys in 'f(x: int) is' '\r' 'if x > 0 then' '\r' 'write_line(' '\r' 'x' '\r' ')' '\r' 'else' '\r' 'size()' '\r' 'fi' '\r' 'si' '\r' 'for i in 1::3 do' '\r' 'f(i)' '\r' 'od' '\r' '\023' '\021'; do printf "$keys"; sleep 0.5; done
} | script -qfec "stty rows 20 cols 90; '$edit' '$work/file.ghul'" "$work/screen" > /dev/null

cat > "$work/expected" <<'END'
f(x: int) is
    if x > 0 then
        write_line(
            x
        )
    else
        size()
    fi
si
for i in 1::3 do
    f(i)
od
END
sed -n '3,14p' "$work/file.ghul" | diff "$work/expected" - || fail "the lines don't start where the compiler says"
rm "$work/expected"

# The compiler finds a declaration in another file of the project, and Ctrl-B goes back to change the first file.
mkdir "$work/project"
cat > "$work/project/ghul-project.json" <<'END'
{ "name": "p", "kind": "program", "targets": ["native"], "sources": ["*.ghul"], "dependencies": { "ghul-runtime": { "version": ">=64.0.0" } } }
END
printf 'twice(3)\nbad_name\n' > "$work/project/main.ghul"
printf '\ntwice(n: int) -> int => n * 2\n' > "$work/project/twice.ghul"
{
    for i in $(seq 100); do if grep -q "Escape closes the list" "$work/screen"; then break; fi; sleep 0.2; done
    printf '\033'
    for i in $(seq 300); do if grep -q "1 problem" "$work/screen"; then break; fi; sleep 0.2; done
    sleep 0.5
    for keys in '\004' 'x' '\023' '\002' 'y' '\023' '\021'; do printf "$keys"; sleep 0.5; done
} | script -qfec "stty rows 12 cols 90; '$edit' '$work/project'" "$work/screen" > /dev/null

[[ "$(sed -n 2p "$work/project/twice.ghul")" == "xtwice(n: int) -> int => n * 2" ]] || fail "the declaration wasn't found"
[[ "$(head -n 1 "$work/project/main.ghul")" == "ytwice(3)" ]] || fail "the editor didn't go back"

# The compiler renames the function in both files, and leaves the text in a comment.
printf 'twice(3) // twice\ntwice(4)\nbad_name\n' > "$work/project/main.ghul"
printf '\ntwice(n: int) -> int => n * 2\n' > "$work/project/twice.ghul"
{
    for i in $(seq 100); do if grep -q "Escape closes the list" "$work/screen"; then break; fi; sleep 0.2; done
    printf '\033'
    for i in $(seq 300); do if grep -q "1 problem" "$work/screen"; then break; fi; sleep 0.2; done
    sleep 0.5
    printf '\033OQ'
    for i in $(seq 100); do if grep -q "Rename twice to" "$work/screen"; then break; fi; sleep 0.2; done
    printf 'double\r'
    for i in $(seq 100); do if grep -q "renamed in 3 places in 2 files" "$work/screen"; then break; fi; sleep 0.2; done
    for keys in '\023' '\021' 'y'; do printf "$keys"; sleep 0.5; done
} | script -qfec "stty rows 12 cols 90; '$edit' '$work/project'" "$work/screen" > /dev/null

[[ "$(sed -n 2p "$work/project/twice.ghul")" == "double(n: int) -> int => n * 2" ]] || fail "the declaration wasn't renamed"
[[ "$(head -n 2 "$work/project/main.ghul" | tr '\n' '|')" == "double(3) // twice|double(4)|" ]] || fail "the uses weren't renamed"

# F12 opens a library's file to read, F1 and F12 work there, and Alt-Left goes back to the project's file.
printf 'use default\nlet n = [1] |> count()\nbad_name\n' > "$work/project/main.ghul"
{
    for i in $(seq 100); do if grep -q "Escape closes the list" "$work/screen"; then break; fi; sleep 0.2; done
    printf '\033'
    for i in $(seq 300); do if grep -q "1 problem" "$work/screen"; then break; fi; sleep 0.2; done
    sleep 0.5
    printf '\033[B\033[F\033[D\033[D\033[D\033[24~'
    for i in $(seq 100); do if grep -q "read-only" "$work/screen"; then break; fi; sleep 0.2; done
    printf 'x'; sleep 0.5; printf '\033OP'; sleep 1
    printf '\033[1;3D'; sleep 0.5
    for keys in 'y' '\023' '\021'; do printf "$keys"; sleep 0.5; done
} | script -qfec "stty rows 12 cols 90; '$edit' '$work/project'" "$work/screen" > /dev/null

grep -q "ghul-runtime: .*read-only" "$work/screen" || fail "the library's file wasn't opened"
grep -q "you can't change a library's file" "$work/screen" || fail "typing in the library's file didn't say why it can't be changed"
grep -q "count\[" "$work/screen" || fail "the name in the library wasn't described"
[[ "$(sed -n 2p "$work/project/main.ghul")" == "let n = [1] |> counyt()" ]] || fail "Alt-Left didn't go back"

# The compiler finds the uses in both files, and formats the file. The spaces show that it did.
printf 'twice(3)\nbad_name\n' > "$work/project/main.ghul"
printf '\ntwice(n: int) -> int => n * 2\nother() -> int   =>   twice(4)\n' > "$work/project/twice.ghul"
{
    for i in $(seq 100); do if grep -q "Escape closes the list" "$work/screen"; then break; fi; sleep 0.2; done
    printf '\033'
    for i in $(seq 300); do if grep -q "1 problem" "$work/screen"; then break; fi; sleep 0.2; done
    sleep 0.5
    printf '\025'
    for i in $(seq 100); do if grep -q "2 uses of twice" "$work/screen"; then break; fi; sleep 0.2; done
    printf 'other\r'; sleep 0.5; printf '\013i'
    for i in $(seq 100); do if grep -q "  formatted" "$work/screen"; then break; fi; sleep 0.2; done
    for keys in '\023' '\027' '\027'; do printf "$keys"; sleep 0.5; done
} | script -qfec "stty rows 12 cols 90; '$edit' '$work/project'" "$work/screen" > /dev/null

grep -q "2 uses of twice" "$work/screen" || fail "the uses weren't found"
grep -qx "other() -> int => twice(4)" "$work/project/twice.ghul" || fail "the file wasn't formatted"

# F5 saves, compiles and runs the program, which reads what is typed. Its output is as expected.
mkdir "$work/runs"
printf 'use default\nwrite_line("name?")\nwrite_line("hello {IO.Std.read_line()}")\n' > "$work/runs/a.ghul"
printf 'name?\nhello xé\n' > "$work/runs/run.expected"
{
    sleep 0.5; printf '\033[15~'
    for i in $(seq 300); do if grep -q "name?" <(tail -c 300 "$work/screen"); then break; fi; sleep 0.2; done
    # The program doesn't get the mouse's reports.
    sleep 0.5; printf 'x\033[<64;3;9Mé\r'
    for i in $(seq 100); do if grep -q "The output is as expected" "$work/screen"; then break; fi; sleep 0.2; done
    printf '\021'
} | script -qfec "stty rows 12 cols 90; '$edit' '$work/runs/a.ghul'" "$work/screen" > /dev/null

grep -q "ended. The output is as expected" "$work/screen" || fail "the program didn't run as expected"

# An error in the program opens its place. Quitting stops a program that is still running.
printf 'use default\nwrite_line(nothing)\n' > "$work/runs/a.ghul"
{
    sleep 0.5; printf '\033[15~'
    for i in $(seq 300); do if grep -q "couldn't be compiled" "$work/screen"; then break; fi; sleep 0.2; done
    sleep 0.5; printf '\021'
} | script -qfec "stty rows 12 cols 90; '$edit' '$work/runs/a.ghul'" "$work/screen" > /dev/null

grep -q "2:12" "$work/screen" || fail "the editor didn't go to the error"

printf 'use default\nwrite_line("goes on {IO.Path.get_temp_file_name().length}")\nwhile true do write_line("more") od\n' > "$work/runs/b.ghul"
{
    sleep 0.5; printf '\033[15~'
    for i in $(seq 300); do if grep -q "lines aren't shown" "$work/screen"; then break; fi; sleep 0.2; done
    printf '\033'; sleep 0.5; printf '\033'
    for i in $(seq 100); do if grep -q "was stopped" "$work/screen"; then break; fi; sleep 0.2; done
    sleep 0.5; printf '\021'
} | timeout 120 script -qfec "stty rows 12 cols 90; '$edit' '$work/runs/b.ghul'" "$work/screen" > /dev/null

grep -q "was stopped" "$work/screen" || fail "the program wasn't stopped"

echo "passed: the editor in a real terminal"
