# ghul-edit

A text editor for the terminal, written in [ghūl](https://ghul.dev). It runs on Linux, and uses the keys that most
desktop editors use.

## installing it

You need the [`ghul`](https://ghul.dev/ghul-command) command. To build the editor:

```sh
cd command
ghul build
```

This writes `command/out/native/edit`, which you can copy to a directory in your `PATH`. To edit a file:

```sh
edit notes.txt
```

If the file doesn't exist, the editor creates it when you save. If you name a directory, the editor opens a file in it and
lists the others.

## keys

| key | effect |
| --- | --- |
| arrows, Home, End, Page Up, Page Down | move. Home goes to the first letter of the line, and to the start of the line if you press it again |
| Ctrl with left or right | move by a word |
| Ctrl with Home or End | move to the start or the end of the file |
| Shift with any of those | select |
| Ctrl-A | select everything |
| Ctrl-C, Ctrl-X, Ctrl-V | copy, cut and paste. If nothing is selected, Ctrl-C and Ctrl-X take the whole line, and Ctrl-V then puts it above the line of the cursor |
| Ctrl-Z, Ctrl-Y | undo and redo |
| Ctrl-F | find text as you type it. Enter or F3 goes to the next match, and Shift-F3 to the previous one. If text in one line is selected, that's the text to find until you type something else |
| Ctrl-R | replace text. The editor asks what to find and what to put there, and then about each place |
| Ctrl-G | go to a line |
| Ctrl-O | open a file, or go to one that's already open |
| Ctrl-W | close the file. If it's the only one, the editor quits |
| Ctrl-/ | make the selected lines comments, or uncomment them |
| Ctrl-] | go to the matching bracket |
| Ctrl-D, F12 or Ctrl-click | go to the declaration of a name |
| Ctrl-B or Alt-Left | go back to where you were before that |
| Alt-Right | go forward again |
| Ctrl-U or Shift-F12 | list the uses of the name at the cursor |
| Ctrl-Space | complete the name at the cursor |
| Ctrl-E or F1 | describe the name at the cursor |
| F2 | rename what the name at the cursor stands for |
| F5 | save, compile and run the program |
| F6 | type the program's input |
| Ctrl-P or F8 | go to the next problem. Shift-F8 goes to the previous one |
| Ctrl-K | open a list of actions, each with a letter that chooses it |
| Ctrl-S | save |
| Ctrl-Q | quit. If you have unsaved changes, the editor asks whether to save them |

If your keyboard doesn't have function keys, use Ctrl-K instead: it has the same actions.

Ctrl-C and Ctrl-X also send the text to your terminal, so that you can paste it in other programs, if your terminal supports the OSC 52 escape
sequence. If the text is too long for that, you can paste it only in the editor. To paste text from another program, use your terminal's own
paste command.

If you search for text in lowercase, the editor also finds it in capitals. If the text you search for has a capital
letter, the case has to match. To find only whole names, press Ctrl-W while the bottom row asks what to find: `min` then doesn't
match `minimum`. Press it again to go back.

When you replace text, press y to replace the selected place, n to leave it, or a to replace that one and all the rest. The editor
starts at the cursor, and goes on from the top of the file when it reaches the end.

Tab types four spaces. If a line in the file starts with a tab when you open it, the key types a tab instead. If you
have selected something, Tab indents the selected lines. Shift-Tab unindents the selected lines. If nothing is
selected, it unindents the line of the cursor.

When you press Enter, the new line starts as far in as the one before it. In a `.ghul` file it starts one step farther in after a
line that starts a block, such as one that ends with `is`, `then` or `=>`. When you type `si`, `fi`, `else` or another word that ends
the block, the editor moves that line back. The compiler tells the editor where the line starts, so this needs compiler 98.5.0 or
later.

## the mouse

The wheel scrolls the text and leaves the cursor where it is. When you type, the editor scrolls back to the cursor. If
the pointer is over a program's output, the wheel scrolls that instead.

A click moves the cursor. Ctrl-click a name to go to its declaration. To select text, drag over it. To scroll while you select, drag below the text or to its top
row. In a list, a click chooses a row. If you rest the pointer on a name in a `.ghul` file, the editor describes it.

In most terminals, hold Shift while you use the mouse to get the terminal's own selection instead of the editor's. You
can then copy text to another program or paste with the middle button. If you always want the terminal's own selection,
set `EDIT_MOUSE` to `none`.

The mouse works in terminals that support xterm's mouse sequences.

## files

The editor opens only UTF-8 text. It keeps the file's line endings, its permissions, and any links to it.

When you save, the editor first writes the whole text to a second file in the same directory, and deletes that file
after it has written yours. If your computer stops while you are saving, look for a file such as `.notes.txt.edit-1`.

If another program changes the file while you have it open, the editor loads it again. You can undo that with Ctrl-Z. If
you have unsaved changes, the editor keeps your text, and asks before it saves over the file.

A control character in the file is shown as `·`.

## working on several files

Press Ctrl-O to list the files of the project. The ones that you have open come first, with the last one that you used at
the top. To shorten the list, type part of a name. To open a file, choose it with the arrows and press Enter. To switch
between two files, press Ctrl-O and then Enter.

If you type a path that isn't in the list, Enter opens that file. If the file doesn't exist, the editor creates it when you
save.

The project is the nearest directory above the first file that has a `ghul-project.json`. If there isn't one, it's the first
file's own directory. The list leaves out hidden files, directories named `out`, and other projects.

Each file keeps its own cursor and its own changes to undo, and you can copy and paste between files. In the list, `*` marks
the files with unsaved changes. Ctrl-S saves only the file that you can see. Ctrl-W closes it, and shows the file that you used before it.
If the file has unsaved changes, the editor asks whether to save them. When you quit, the editor asks about each file with
unsaved changes.

To save the text as another file, press Ctrl-K and then A, and type its name. The editor then shows the other file. The first file
stays open, but without the changes that you hadn't saved.

## colors

The editor shows the source in `.ghul` files in color. It uses colors for a dark background, unless your terminal sets
`COLORFGBG` to say that it has a light one. To choose yourself, set `EDIT_THEME` to `dark`, `light` or `none`. If you set
`NO_COLOR`, the editor doesn't use colors.

## help from the compiler

While you edit a `.ghul` file, the editor runs the ghūl compiler to check it. It underlines errors and warnings. The
bottom row shows how many there are, and it shows the message for the line that the cursor is in. To see all the messages, press
Ctrl-K and then L.

If there is a `ghul-project.json` in the file's directory, or in one above it, the compiler checks the file with the rest
of that project. If not, it checks the file with the other `.ghul` files in the same directory and in those below it. If
the file has fewer errors when it's checked without those other files, the editor leaves them out. In a large project, the
first check can take many seconds. You can go on editing until it finishes.

When you type a `.`, or press Ctrl-Space, the editor lists the names that you can write there. Go on typing to shorten the
list. To choose a name, use the arrows, then press Enter or Tab. Escape closes the list.

Ctrl-E shows the declaration and the documentation of the name at the cursor, and the whole message if the line has an
error or a warning. To see the same without moving the cursor, rest the pointer on the name for half a second. While the
cursor is in the arguments of a call, the bottom row shows the function's parameters.

Ctrl-D goes to the declaration of the name at the cursor, and opens the file that it's in. If the name has several
declarations, the editor lists them. Ctrl-B goes back.

If the name is declared in a library, the editor opens the library's file to read. The bottom row shows the library's name and
`read-only`, and you can't change or save the file. Ctrl-D, Ctrl-E and Ctrl-U work there too. To make a copy that you can change, press Ctrl-K
and then A.

Ctrl-U lists each place in the project that uses the name at the cursor, with its line. To shorten the list, type part of a file name
or of a line. Press Enter to go to a place, and Ctrl-B to go back. In a library's file, the list also has the uses in libraries.

F2 renames a variable, function, type or member. Type the new name and press Enter. The compiler finds every use of it in the
project, so other things with the same name stay as they are. The editor opens the files that change, but doesn't save them. Ctrl-Z
undoes the change in the file that you can see. You can't rename what a library declares. The compiler doesn't check first
whether something else already has the new name.

To format the file, press Ctrl-K and then I. Ctrl-Z undoes it. The compiler doesn't format a file that has a syntax error.

The compiler checks each file with the unsaved text of the others that you have open. It doesn't check a file from another
project.

The editor uses the compiler that `ghul build` uses. If it can't find the `ghul` command, it shows a message, and
you can edit the file without the checks.

## running the program

F5 saves the project's files, then compiles and runs the program. What it writes goes in a panel under the text. If the file
isn't in a project, the editor runs the file by itself. If the compiler finds an error, the editor goes to the first one.

If there is a file `run.in` in the project's directory, the program reads its input from there. If not, you can type the input
while the program runs: type a line and press Enter. Ctrl-D ends the input. Escape goes back to the text, and F6 goes to the input
again.

If there is a file `run.expected`, the editor compares it with what the program writes to its standard output. When the program ends,
the panel shows that the output is as expected, or marks the first line that isn't.

The wheel, Ctrl-Up, Ctrl-Down, Ctrl-Page Up and Ctrl-Page Down scroll the panel. A click in the panel goes to the input. Escape stops the program, and closes the panel if the
program has ended. The panel keeps only the last few thousand lines, but the editor compares all of the output.

## using it in a program

`src/` is a source library that doesn't depend on Linux. Name it in your `ghul-project.json`, and the `ghul` command
fetches it and compiles it into your program:

```json
"ghul-edit": {
    "git": "https://github.com/ghul-lang/ghul-edit",
    "version": ">=0.2.0"
}
```

The editor reads the compiler's replies by reflection, so add this to your program's `ghul-project.json` too:

```json
"language": { "reflection": "roots" }
```

Your program implements `Editing.System`, which gives the editor the size of the screen. To use your system's clipboard,
implement its `copy` and `paste` too. `command/main.ghul` and `command/linux.ghul` are an example. To have colors, set the editor's `palette` before you call `run`. To have errors and
warnings, set its `analyzer` to an `Editing.GHUL_ANALYZER`, and give that a connection to the compiler: `command/analyzer.ghul` is one
that starts it. Your connection has to pass on every line that the compiler writes, starting with the first one, which lists what that
compiler can do. To run programs, set its `runner`:
`command/runner.ghul` is one that uses the `ghul` command.

If your program has a coding agent, implement `Editing.Assistant` and set the editor's `assistant`. When the user presses Ctrl-T and types a
request, the editor saves the project's files and gives your program the request, with the line, the selected text and the compiler's message for the line.

To save files without Ctrl-S, set `saves_after` to a number of milliseconds. The editor then saves a file that long after the last change to it, and
also when the user closes the file or quits. With Ctrl-Z, the user can also undo changes from before those saves. If another program has changed the file, the editor doesn't save it
until the user presses Ctrl-S.

If you don't want the editor to use the mouse, set `uses_mouse` to false before you call `run`.

If the compiler behind your connection reads files itself, implement the connection's `close` method: the editor calls it when the
user closes a file.

To open another file while the editor runs, call its `open` method. If you call it with a directory, the editor lists the files.

If your system limits a program's memory, set `refusal` to a function that returns a message when there isn't enough for another
file. The editor then shows the message and keeps the files that are open.

## running the tests

```sh
tests/run.sh
```
