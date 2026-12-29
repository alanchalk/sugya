# 13. Layout and components

**You will learn to** use check boxes, sliders and choices, place things side by
side, and show a long list.

You need: frames and fields from [lesson 12](12-windows.md), and
[lists](10-lists.md).

## Step 1: components that hold a value

You know how a text field works: give it the current value, and store what it
returns. All other components work in exactly the same way. A check box holds true or
false:

```text
לשנא דארמית
אייתי כוותא
יהא זיתים ליהוי לאו

כוותא.התחל("פיצה", 320, 200)
כל כמה ד כוותא.פעיל() {
    זיתים ליהוי כוותא.סימון("עם זיתים", זיתים)
    אי זיתים {
        כוותא.כתוב("פיצה עם זיתים")
    } ואי לאו {
        כוותא.כתוב("פיצה רגילה")
    }
}
```

&lrm;`זיתים` means "olives". A slider holds a number between two limits:

```text
לשנא דארמית
אייתי כוותא
יהא כמות ליהוי 1

כוותא.התחל("פיצה", 320, 200)
כל כמה ד כוותא.פעיל() {
    כוותא.כתוב("כמות: " צרף כמות)
    כמות ליהוי כוותא.מחוון(כמות, 1, 10)
}
```

These are the components that hold a value:

| Component | It returns |
|---|---|
| `כוותא.סימון(name, value)` | 1 if it is checked, otherwise 0 |
| `כוותא.מחוון(value, min, max)` | the chosen number |
| `כוותא.בחירה(list, position)` | the position of the chosen item |
| `כוותא.שדה(text)` | one line of text |
| `כוותא.עורך(text, lines)` | text of several lines |

## Step 2: choose from a list

&lrm;`בחירה` takes a list of text. It returns a position, and not the text itself:

```text
לשנא דארמית
אייתי כוותא
יהא גדלים ליהוי ["קטנה", "בינונית", "גדולה"]
יהא מחירים ליהוי [20, 30, 40]
יהא גודל ליהוי 1

כוותא.התחל("פיצה", 320, 240)
כל כמה ד כוותא.פעיל() {
    גודל ליהוי כוותא.בחירה(גדלים, גודל)
    כוותא.כתוב("פיצה " צרף גדלים[גודל])
    כוותא.כתוב("מחיר: " צרף מחירים[גודל])
}
```

Why a position? Because it works with more than one list. `גדלים[גודל]` is the name
of the size, and `מחירים[גודל]` is its price. What is chosen when the program starts?
Position 1, which is the second item.

## Step 3: side by side

So far each component was below the one before it. Put components between
`כוותא.שורה` ("row") and `כוותא.סוף` ("end") to place them side by side:

```text
לשנא דארמית
אייתי כוותא
יהא תשובה ליהוי ""

כוותא.התחל("שאלה", 320, 200)
כל כמה ד כוותא.פעיל() {
    כוותא.כתוב("עם זיתים?")
    כוותא.שורה(2)
        אי כוותא.כפתור("כן") {
            תשובה ליהוי "כן"
        }
        אי כוותא.כפתור("לא") {
            תשובה ליהוי "לא"
        }
    כוותא.סוף()
    כוותא.כתוב("תשובה: " צרף תשובה)
}
```

A row starts at the right, as Hebrew does. The number in the parentheses is a number
of equal parts. There are three kinds:

| Row | Meaning |
|---|---|
| `כוותא.שורה()` | each component is as wide as it needs |
| `כוותא.שורה(2)` | two equal parts |
| `כוותא.שורה([1, 2])` | two parts, the second twice as wide |

Every `שורה` needs its own `סוף`. The extra spaces inside the row have no meaning for
Sugya, but they help you see where it ends.

## Step 4: a form

What if a row with two parts gets four components? When it is full, it continues on a
new line. So one row is enough for a whole form with labels on one side:

```text
לשנא דארמית
אייתי כוותא
יהא גדלים ליהוי ["קטנה", "בינונית", "גדולה"]
יהא גודל ליהוי 1
יהא כמות ליהוי 1

כוותא.התחל("פיצה", 380, 200)
כוותא.גמיש(280, 160)
כל כמה ד כוותא.פעיל() {
    כוותא.שורה([1, 2])
        כוותא.כתוב("גודל")
        גודל ליהוי כוותא.בחירה(גדלים, גודל)
        כוותא.כתוב("כמות: " צרף כמות)
        כמות ליהוי כוותא.מחוון(כמות, 1, 10)
    כוותא.סוף()
}
```

&lrm;`כוותא.גמיש(280, 160)` ("flexible") lets the user resize the window, but not make it
smaller than this. Try it. The layout adapts by itself, because every frame
calculates it again.

To put several components below each other inside one part of a row, place them
between `כוותא.עמודה()` ("column") and `כוותא.סוף()`.

## Step 5: a list that can be long

To show a list, draw one line for each item, with the loop from
[lesson 10](10-lists.md). There may be more lines than fit, so put them between
`כוותא.גלילה(height)` and `כוותא.סוף()`. That area has a fixed height, and scrolls
when it is full:

```text
לשנא דארמית
אייתי כוותא
יהא הזמנות ליהוי סדרא מילתא()
יהא חדשה ליהוי ""
יהא נ ליהוי 0

כוותא.התחל("הזמנות", 360, 300)
כל כמה ד כוותא.פעיל() {
    חדשה ליהוי כוותא.שדה(חדשה)
    אי כוותא.כפתור("הזמן") {
        הזמנות.הוסף(חדשה)
        חדשה ליהוי ""
    }
    כוותא.גלילה(120)
        נ ליהוי 0
        כל כמה ד נ זוטר הזמנות.מנין() {
            כוותא.כתוב(הזמנות[נ])
            נ אוסיף 1
        }
    כוותא.סוף()
}
```

Two details are easy to miss:

- &lrm;`נ ליהוי 0` is **inside** the window loop. Every frame draws the whole list from
  its beginning. Without this line, the list would be visible for one frame only.
- &lrm;`חדשה ליהוי ""` empties the field. The field shows what the variable says, so to
  change a field, change its variable.

## Common mistake

Forgetting a `כוותא.סוף()`. The compiler cannot see this, but the program stops at the
end of the first frame, and the message says that a `סוף` is missing:
`חסר כוותא.סוף()`. Count your rows, columns and scrolling areas, and give each one
its end.

## Remember

- Every component: give the value, store the result.
- &lrm;`בחירה` returns a position, which you can use in several lists.
- &lrm;`שורה`, `עמודה` and `גלילה` each end with `סוף`.
- Draw a list with a loop that starts at 0 in every frame.

## Questions

**1.** You want a row with a wide field and a narrow button to its left. Which is
right: `כוותא.שורה([3, 1])` or `כוותא.שורה([1, 3])`? Which component do you write
first?

<details>
<summary>Solution</summary>

&lrm;`כוותא.שורה([3, 1])`, with the field first. A row starts at the right, so the first
part is the one on the right.

</details>

**2.** Write a calculator: two sliders from 0 to 100, a choice between addition,
subtraction and multiplication, and the result in large letters. Show the number
beside each slider.

<details>
<summary>Solution</summary>

```text
לשנא דארמית
אייתי כוותא
יהא פעולות ליהוי ["חיבור", "חיסור", "כפל"]
יהא פעולה ליהוי 0
יהא א ליהוי 5
יהא ב ליהוי 3
יהא תוצאה ליהוי 0

כוותא.התחל("מחשבון", 360, 260)
כוותא.גמיש(280, 220)
כל כמה ד כוותא.פעיל() {
    כוותא.שורה([1, 3])
        כוותא.כתוב("" צרף א)
        א ליהוי כוותא.מחוון(א, 0, 100)
        כוותא.כתוב("" צרף ב)
        ב ליהוי כוותא.מחוון(ב, 0, 100)
        כוותא.כתוב("פעולה")
        פעולה ליהוי כוותא.בחירה(פעולות, פעולה)
    כוותא.סוף()
    תוצאה ליהוי א אוסיף ב
    אי פעולה שוי 1 {
        תוצאה ליהוי א בציר ב
    }
    אי פעולה שוי 2 {
        תוצאה ליהוי א זימני ב
    }
    כוותא.כתוב("תוצאה: " צרף תוצאה, 26)
}
```

There is no button to calculate. Every frame calculates the result again, so it is
always correct.

</details>

**3.** Combine the steps into a program for ordering pizza: a form with a size and an
amount, a check box for olives, a button that adds the order to a scrolling list as
one line of text, and a button that empties the list.

<details>
<summary>Hint</summary>

To empty a list, replace it with a new one: `סדרא מילתא()`.

</details>

<details>
<summary>Solution</summary>

```text
לשנא דארמית
אייתי כוותא
יהא גדלים ליהוי ["קטנה", "בינונית", "גדולה"]
יהא גודל ליהוי 1
יהא כמות ליהוי 1
יהא זיתים ליהוי לאו
יהא הזמנות ליהוי סדרא מילתא()
יהא הזמנה ליהוי ""
יהא נ ליהוי 0

כוותא.התחל("פיצה", 420, 420)
כל כמה ד כוותא.פעיל() {
    כוותא.שורה([1, 2])
        כוותא.כתוב("גודל")
        גודל ליהוי כוותא.בחירה(גדלים, גודל)
        כוותא.כתוב("כמות: " צרף כמות)
        כמות ליהוי כוותא.מחוון(כמות, 1, 10)
    כוותא.סוף()
    זיתים ליהוי כוותא.סימון("עם זיתים", זיתים)

    כוותא.שורה(2)
        אי כוותא.כפתור("הזמן") {
            הזמנה ליהוי כמות צרף " פיצה " צרף גדלים[גודל]
            אי זיתים {
                הזמנה ליהוי הזמנה צרף " עם זיתים"
            }
            הזמנות.הוסף(הזמנה)
        }
        אי כוותא.כפתור("בטל הכל") {
            הזמנות ליהוי סדרא מילתא()
        }
    כוותא.סוף()

    כוותא.גלילה(120)
        נ ליהוי 0
        כל כמה ד נ זוטר הזמנות.מנין() {
            כוותא.כתוב(הזמנות[נ])
            נ אוסיף 1
        }
    כוותא.סוף()
}
```

</details>

For a finished program that uses this lesson, see
[examples/13-layout.sugya](../examples/13-layout.sugya).

---

Previous: [Windows](12-windows.md) | [All lessons](README.md) | Next: [Drawing and animation](14-drawing.md)
