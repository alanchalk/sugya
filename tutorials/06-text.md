# 6. Text

Text can be stored, joined, passed to functions and returned.

```text
לשנא דארמית
מהלך מילתא חזור(מילתא קטע, פעמים) {
    יהא תוצאה ליהוי ""
    כל כמה ד פעמים טפי 0 {
        תוצאה ליהוי תוצאה צרף קטע
        פעמים ליהוי פעמים בציר 1
    }
    הדר תוצאה
}

יהא שם ליהוי "אביי"
יהא גיל ליהוי 35
תא שמע("שלמא " צרף שם)
תא שמע(שם צרף " בן " צרף גיל)
תא שמע("בעוד שנה " צרף (גיל אוסיף 1))
תא שמע(חזור("=-", 5))
```

The file is [examples/06-text.sugya](examples/06-text.sugya). Run it:

```sh
./sugya run tutorials/examples/06-text.sugya
```

It prints:

```text
שלמא אביי
אביי בן 35
בעוד שנה 36
=-=-=-=-=-
```

## Joining

`צרף` joins two values. Numbers become text automatically.

`צרף` and `אוסיף` have the same priority and run from left to right, so
parentheses matter in `צרף (גיל אוסיף 1)`: add first, then join.

## Text in functions

Two words name the basic types: `מילתא` is text and `מנינא` is a number. Write a
type before the name it describes:

```text
מהלך מילתא חזור(מילתא קטע, פעמים) {
```

The function returns text, `קטע` is text, and `פעמים` has no type, so it is a
number. A function that returns text must reach a `הדר` on every path.

## Text methods

Text has methods, called with a dot. Each returns a new value and leaves the
original unchanged:

```text
לשנא דארמית
יהא שם ליהוי "  רב פפא "
שם ליהוי שם.קצוץ()
תא שמע(שם.מנין())
תא שמע(שם[0])
תא שמע(שם.קטע(3, 6))
תא שמע(שם.החלף("רב", "מר"))
אי שם.פותח("רב ") { תא שמע("חכם") }
אי שם שוי "רב פפא" { תא שמע("זהו") }
```

It prints:

```text
6
ר
פפא
מר פפא
חכם
זהו
```

Positions start at 0, and `קטע` stops before its second position. Text can be
compared with other text. The [README](../README.md#text) lists every method.

## What text cannot do

Text cannot be used in arithmetic:

```text
לשנא דארמית
תא שמע("5" אוסיף 1)
```

```text
קשיא בשורה 2 — ציפיתי למנינא וקיבלתי מילתא
```

The message says a number was expected and text was received. A variable also
keeps its type, so one that holds a number cannot later hold text.

## Exercise

Write a function that returns a triangle of stars with a given height, and print
one of height 4. Use `\n` between the rows.

One solution is in [solutions/06-text.sugya](solutions/06-text.sugya).

---

Previous: [Functions](05-functions.md) | [All lessons](README.md) | Next: [Classes](07-classes.md)
