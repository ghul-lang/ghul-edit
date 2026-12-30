# Cloud code review brief

What this repository is, and what to watch for in it. Everything else - what PR
context is available, how to post a review, what makes a finding worth raising,
comment hygiene, PR-description shape, the versioning mechanism - comes from the
review workflow's runtime notes. Don't restate it here: this file is read first,
so a stale copy would silently override the current text.

## What this repo is

`ghul-edit` is a text editor for the terminal, written in ghūl. `src/` is a
source library: a project names this repository in its `ghul-project.json`, and
`ghul` compiles the library into the program. A release is a git tag. `command/`
is the program for Linux, and uses the library as any other project does.

`src/text/` has the text, the cursor, the selection and undo, and doesn't use a
terminal. `src/terminal/` draws the screen. `src/` also has what each key does.

## What to watch for here

- **Never lose or damage a user's file.** Saving writes a new file and then puts
  it in place of the old one. A file that can't be read as UTF-8 isn't opened.
  Saving a text that wasn't changed gives the same bytes, with its line ends.
- **Undo gives back exactly what was there.** All changes to the text go through
  one operation, which records what it replaced.
- **The terminal is given back** as it was, also after an exception.
- **Positions.** A position in a line is in UTF-16 code units, and a column on the
  screen isn't. The cursor is never inside a surrogate pair, or between a
  character and a mark that goes on it.
- **What the library needs of the system** is only the keyboard, standard output,
  files and the screen's size. It asks for the size through a trait, so that a
  program for another system can use the library.
- **The README stays true**, its table of keys above all.

## Versioning

Major means a consumer's existing program stops compiling. Minor means
additions. Patch is a fix that a correct program can't tell apart.

Before 1.0.0, the interface isn't stable yet, so a change that stops a consumer's
program from compiling raises the minor version, and the PR description says
what consumers have to change.
