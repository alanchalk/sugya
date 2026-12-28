# 3. Input and conditions

This lesson reads a number from the keyboard and decides what to do with it.

```text
לשנא דארמית
תא שמע("בן כמה אתה?")
יהא גיל ליהוי בעי()

אי גיל זוטר 0 או גיל טפי 120 {
    תא שמע("גיל לא סביר")
} ואי לאו {
    אי גיל טפי או שוי 13 {
        תא שמע("הגעת למצוות")
    } ואי לאו {
        תא שמע("עוד מעט")
        תא שמע(13 בציר גיל)
    }
}
```

The file is [examples/03-conditions.sugya](examples/03-conditions.sugya). Run it:

```sh
./sugya run tutorials/examples/03-conditions.sugya
```

With the input `10`, it prints:

```text
בן כמה אתה?
עוד מעט
3
```

## Reading a number

`בעי()` waits for a whole number followed by Enter. Anything else stops the
program with an error.

## Choosing

`אי` ("if") runs its block when the condition is true. `ואי לאו` ("and if not")
runs the other one. Put `} ואי לאו {` together on one line, as above. There is
no "else if", so put another `אי` inside the `ואי לאו` block.

| Word | Meaning |
|---|---|
| `שוי` | equal |
| `שאני` | not equal |
| `טפי` | greater than |
| `זוטר` | less than |
| `טפי או שוי` | greater or equal |
| `זוטר או שוי` | less or equal |
| `ובהדי` | and |
| `או` | or |
| `לא` | not |

`אין` is true and `לאו` is false. They are really the numbers 1 and 0, and any
number other than 0 counts as true.

`ובהדי` and `או` skip the right side when the left side already settles the
answer. This makes the following safe even when `ב` is 0:

```text
אי ב שאני 0 ובהדי א שיורא ב שוי 0 {
```

## Common mistake

Variables must be declared outside blocks:

```text
לשנא דארמית
אי אין {
    יהא א ליהוי 5
}
```

```text
קשיא בשורה 3 — יש להכריז על משתנים מחוץ לבלוק
```

Declare the variable above the `אי` and assign to it inside.

## Exercise

Read a number and print whether it is even (`זוגי`) or odd (`אי זוגי`).

One solution is in [solutions/03-conditions.sugya](solutions/03-conditions.sugya).

---

Previous: [Numbers and variables](02-numbers.md) | [All lessons](README.md) | Next: [Loops](04-loops.md)
