# 1. Hello, world

By the end of this lesson you will have run a Sugya program and changed it.

## Before you start

You need a Mac with Apple's Command Line Tools. If `cc --version` prints an
error in Terminal, install them:

```sh
xcode-select --install
```

Then open Terminal in the main Sugya folder, the one that contains the `sugya`
file, and allow it to run:

```sh
chmod +x sugya
```

Run all commands in this series from that folder.

## The program

```text
לשנא דארמית
פירושא התוכנית הראשונה שלי
תא שמע("שלמא עלמא")
תא שמע(42)
תא שמע("שורה אחת\nשורה שנייה")
```

The file is [examples/01-hello.sugya](examples/01-hello.sugya). Run it:

```sh
./sugya run tutorials/examples/01-hello.sugya
```

It prints:

```text
שלמא עלמא
42
שורה אחת
שורה שנייה
```

- **The first line** must be exactly `לשנא דארמית`. It turns on the word-based
  language used throughout this series.
- **`תא שמע`** ("come and hear") prints a value and ends the line.
- **`פירושא`** starts a comment. Everything after it on the line is ignored.
- **Text** goes in double quotes. Inside it, `\n` starts a new line, `\t` is a
  tab, `\"` is a quote and `\\` is a backslash.
- **Each statement** gets its own line. There are no semicolons.

Type code in its logical order. An editor may show punctuation in a surprising
place on right-to-left lines, but the file is still correct.

## When something goes wrong

Sugya checks the whole program before running it. Forget a closing quote:

```text
לשנא דארמית
תא שמע("שלמא)
```

```text
קשיא בשורה 2 — חסרות מרכאות
```

The message starts with `קשיא` ("a difficulty") and the line number. Here it
says that quotation marks are missing.

## Exercise

Print your name, where you live and your favorite number, on three lines.

One solution is in [solutions/01-hello.sugya](solutions/01-hello.sugya).

---

[All lessons](README.md) | Next: [Numbers and variables](02-numbers.md)
