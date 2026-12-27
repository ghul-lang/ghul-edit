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

If the file doesn't exist, the editor creates it when you save.

## keys

| key | effect |
| --- | --- |
| arrows, Home, End, Page Up, Page Down | move |
| Ctrl with left or right | move by a word |
| Ctrl with Home or End | move to the start or the end of the file |
| Shift with any of those | select |
| Ctrl-A | select everything |
| Ctrl-C, Ctrl-X, Ctrl-V | copy, cut and paste |
| Ctrl-Z, Ctrl-Y | undo and redo |
| Ctrl-F | find text as you type it. Enter or F3 goes to the next match, and Shift-F3 to the previous one |
| Ctrl-G | go to a line |
| Ctrl-S | save |
| Ctrl-Q | quit. If you have unsaved changes, the editor asks whether to save them |

Copying and pasting works inside the editor. To paste from another program, use your terminal's own paste command.

If you search for text in lowercase, the editor also finds it in capitals. If the text you search for has a capital
letter, the case has to match.

Tab types four spaces. If a line in the file starts with a tab when you open it, the key types a tab instead.

## files

The editor opens only UTF-8 text. It keeps the file's line endings, its permissions, and any links to it.

When you save, the editor first writes the whole text to a second file in the same directory, and deletes that file
after it has written yours. If your computer stops while you are saving, look for a file such as `.notes.txt.edit-1`.

If another program has changed the file since you opened it, the editor asks before it saves over it.

A control character in the file is shown as `·`.

## colors

The editor shows the source in `.ghul` files in color. It uses colors for a dark background, unless your terminal sets
`COLORFGBG` to say that it has a light one. To choose yourself, set `EDIT_THEME` to `dark`, `light` or `none`. If you set
`NO_COLOR`, the editor doesn't use colors.

## using it in a program

`src/` is a source library that doesn't depend on Linux. Name it in your `ghul-project.json`, and the `ghul` command
fetches it and compiles it into your program:

```json
"ghul-edit": {
    "git": "https://github.com/ghul-lang/ghul-edit",
    "version": ">=0.2.0"
}
```

Your program implements `Editing.System`, which gives the editor the size of the screen. `command/main.ghul` and
`command/linux.ghul` are an example. To have colors, set the editor's `palette` before you call `run`.

## running the tests

```sh
tests/run.sh
```
