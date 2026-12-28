# 4. Loops

A loop repeats a block. Sugya has one kind, `כל כמה ד` ("as long as").

```text
לשנא דארמית
פירושא ספירה לאחור
יהא נ ליהוי 3
כל כמה ד נ טפי 0 {
    תא שמע(נ)
    נ ליהוי נ בציר 1
}

פירושא סכום המספרים עד שמוקלד אפס, בלי השליליים
תא שמע("הקלד מספרים, אפס לסיום")
יהא סכום ליהוי 0
יהא קלט ליהוי 0
כל כמה ד אין {
    קלט ליהוי בעי()
    אי קלט שוי 0 {
        פוק
    }
    אי קלט זוטר 0 {
        זיל
    }
    סכום ליהוי סכום אוסיף קלט
}
תא שמע(סכום)
```

The file is [examples/04-loops.sugya](examples/04-loops.sugya). Run it:

```sh
./sugya run tutorials/examples/04-loops.sugya
```

With the input `5`, `-2`, `8`, `0`, it prints:

```text
3
2
1
הקלד מספרים, אפס לסיום
13
```

## How it works

The condition is checked before each round. The first loop stops when `נ`
reaches 0. If you forget the line that changes `נ`, the loop never ends. Press
Control-C to stop a program that is stuck.

## Leaving early

- **`פוק`** ("go out") leaves the loop.
- **`זיל`** ("go") skips to the next round.

The second loop runs `כל כמה ד אין`, which is always true, so `פוק` is its only
way out. Negative numbers reach `זיל` and are never added.

In nested loops, both words affect the innermost one.

## Common mistake

Using `פוק` outside a loop:

```text
לשנא דארמית
פוק
```

```text
קשיא בשורה 2 — מחוץ ללולאה
```

## Exercise

Print the multiplication table from 1 to 3, one result per line, using a loop
inside a loop. Remember to declare both counters at the top.

One solution is in [solutions/04-loops.sugya](solutions/04-loops.sugya).

---

Previous: [Input and conditions](03-conditions.md) | [All lessons](README.md) | Next: [Functions](05-functions.md)
