# 1. Hello, world

**You will learn to** run a program, print text and numbers, write comments, and
read an error message.

## Before you start

You need a Mac with Apple's Command Line Tools. If `cc --version` prints an
error in Terminal, install them:

```sh
xcode-select --install
```

On Linux or Windows, follow the [README](../README.md#1-requirements) instead.

Open Terminal in the main Sugya folder, the one that contains the `sugya` file,
and allow it to run:

```sh
chmod +x sugya
```

Run all commands in this series from that folder.

## Step 1: the smallest program

In the main Sugya folder, create a file named `practice.sugya`. Type these two
lines into it and save:

```text
לשנא דארמית
תא שמע("שלמא עלמא")
```

Now run it:

```sh
./sugya run practice.sugya
```

```text
שלמא עלמא
```

You have written a program. It has two parts:

- &lrm;**`לשנא דארמית`** ("the Aramaic language") must be the first line of every
  program in this series, exactly as written.
- &lrm;**`תא שמע`** ("come and hear") prints whatever is in the parentheses, and then
  ends the line.

You will use `practice.sugya` in every lesson. For each new program, replace what
is in the file, save it, and run the same command. Type the programs instead of
copying them. You will notice details that you miss when you only read.

An editor may show punctuation in a surprising place on right-to-left lines. Type
everything in the order you would say it, and the file is correct.

## Step 2: several statements

A program is a list of statements. Sugya carries them out from top to bottom.
Before you run this one, decide what it will print:

```text
לשנא דארמית
תא שמע("אחת")
תא שמע("שתים")
תא שמע(3)
```

```text
אחת
שתים
3
```

Each statement has its own line. There is nothing to write at the end of a line.

## Step 3: text and numbers

Text is always in double quotes. A number is not. The difference matters, because
Sugya prints text exactly as it is, but it calculates with numbers. Here `אוסיף`
means "plus":

```text
לשנא דארמית
תא שמע(2 אוסיף 3)
תא שמע("2 אוסיף 3")
```

```text
5
2 אוסיף 3
```

The quotes turned the second line into plain letters, so nothing was calculated.

## Step 4: special characters

How do you print a quote, if a quote ends the text? Put a backslash before it. A
backslash gives the next character a special meaning:

| Write | To get |
|---|---|
| `\n` | a new line |
| `\t` | a tab |
| `\"` | a quote |
| `\\` | a backslash |

```text
לשנא דארמית
תא שמע("שורה אחת\nשורה שנייה")
תא שמע("הוא אמר \"שלום\"")
```

```text
שורה אחת
שורה שנייה
הוא אמר "שלום"
```

One `תא שמע` printed two lines, because of the `\n` in the middle.

## Step 5: comments

&lrm;`פירושא` ("explanation") starts a comment. Sugya ignores the rest of that line.
Comments are for people who read the program, including you next month:

```text
לשנא דארמית
פירושא מדפיס את גילו של אביי
תא שמע(35)
```

```text
35
```

## Step 6: make a mistake on purpose

Everyone makes mistakes when programming, so learn what they look like. Leave out
the closing quote:

```text
לשנא דארמית
תא שמע("ראשון")
תא שמע("שלמא)
```

```text
קשיא בשורה 3 — חסרות מרכאות
```

An error starts with `קשיא` ("a difficulty"), and then gives the line and the
reason: line 3, missing quotes.

Did you notice that `ראשון` was not printed, although line 2 is correct? Sugya
checks the **whole** program first, and runs it only if there are no errors.

## Remember

- The first line is `לשנא דארמית`.
- &lrm;`תא שמע(...)` prints a value on a line of its own.
- Text is in quotes; numbers are not.
- &lrm;`קשיא` gives the line number. Look there first.

## Questions

Answer each one before you open its solution.

**1.** What does this program print?

```text
לשנא דארמית
תא שמע("א\nב")
פירושא תא שמע("ג")
תא שמע("4 אוסיף 4")
```

<details>
<summary>Solution</summary>

```text
א
ב
4 אוסיף 4
```

`\n` splits the first text into two lines. Line 3 is a comment, so `ג` is never
printed. The last text is in quotes, so nothing is calculated.

</details>

**2.** This program has two mistakes. Find them without running it.

```text
תא שמע("שלום")
תא שמע(שלום)
```

<details>
<summary>Solution</summary>

The first line `לשנא דארמית` is missing, and the second `שלום` has no quotes.
Without quotes, Sugya thinks that `שלום` is the name of a variable, which is the
subject of the next lesson.

</details>

**3.** Write a program that prints your name, where you live, and your favorite
number, on three lines. Then do it again with only two `תא שמע`.

<details>
<summary>Solution</summary>

```text
לשנא דארמית
תא שמע("שמי אביי")
תא שמע("אני גר בפומבדיתא")
תא שמע(278)
```

With two statements, join the first two lines with `\n`:

```text
לשנא דארמית
תא שמע("שמי אביי\nאני גר בפומבדיתא")
תא שמע(278)
```

</details>

For a finished program that uses this lesson, see
[examples/01-hello.sugya](../examples/01-hello.sugya).

---

[All lessons](README.md) | Next: [Numbers and variables](02-numbers.md)
