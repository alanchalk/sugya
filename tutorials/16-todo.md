# 16. Project: a to-do list

**You will learn to** build a complete application, and keep its data separate from
what the window shows.

You need: [lists](10-lists.md), [layout](13-layout.md) and
[keys](15-events.md).

## The plan

The user types a task, adds it to a list, and checks it when it is done. Finished
tasks can be hidden or removed, and the window says how many are left.

In [lesson 11](11-project.md) you looked for things and actions first. In a window
program, one question comes before that: **what must the program remember?**
Everything on the screen is drawn from it.

- the tasks (`מטלות`), a list of text
- for each task, whether it is done (`גמורות`), a list of numbers
- the text in the field, and whether finished tasks are hidden

The first two belong together, so they go in a class, `רשימה`. Task number `נ` is
`מטלות[נ]`, and `גמורות[נ]` tells whether it is done. The two lists must always have the
same length. A class is a good place to make sure of that.

## Step 1: the data, without a window

Write and test the data first. It is much easier to check a few printed numbers than a
window:

```text
לשנא דארמית
מינא רשימה(סדרא מילתא מטלות, סדרא מנינא גמורות) {
    מהלך הוסף(מילתא מטלה) {
        אי מטלה.קצוץ() שאני "" {
            דידי.מטלות.הוסף(מטלה.קצוץ())
            דידי.גמורות.הוסף(לאו)
        }
    }

    מהלך נותרו() {
        יהא נ ליהוי 0
        יהא סכום ליהוי 0
        כל כמה ד נ זוטר דידי.מטלות.מנין() {
            סכום ליהוי סכום אוסיף לא דידי.גמורות[נ]
            נ ליהוי נ אוסיף 1
        }
        הדר סכום
    }
}

יהא ר ליהוי רשימה(סדרא מילתא(), סדרא מנינא())
ר.הוסף("לקנות לחם")
ר.הוסף("   ")
ר.הוסף("ללמוד")
ר.גמורות[0] ליהוי אין
תא שמע(ר.מטלות.מנין())
תא שמע(ר.נותרו())
```

```text
2
1
```

- &lrm;`הוסף` ignores a task that has only spaces, and `קצוץ` removes spaces at the ends. It
  adds to both lists, so they stay equally long.
- &lrm;`נותרו` ("are left") counts. `לא` turns 0 into 1 and 1 into 0, so each unfinished task
  adds 1.

## Step 2: show it

Now the window. Add a method to the class that draws one check box for each task:

```text
    מהלך צייר(הסתר) {
        יהא נ ליהוי 0
        כל כמה ד נ זוטר דידי.מטלות.מנין() {
            אי לא (הסתר ובהדי דידי.גמורות[נ]) {
                דידי.גמורות[נ] ליהוי כוותא.סימון(דידי.מטלות[נ], דידי.גמורות[נ])
            }
            נ ליהוי נ אוסיף 1
        }
    }
```

The line in the middle is the pattern that you know: give the component its value, and
store the result. This time the value is in a list.

&lrm;`הסתר` ("hide") is a parameter. A task is skipped only if finished tasks are hidden
**and** this one is finished.

Now delete the test lines at the end, but keep `יהא ר`. Put the two imports after the
first line, and write a first, simple window:

```text
אייתי כוותא
אייתי אירועים
```

```text
יהא חדשה ליהוי ""

כוותא.התחל("מטלות", 380, 480)
כל כמה ד כוותא.פעיל() {
    חדשה ליהוי כוותא.שדה(חדשה)
    אי כוותא.כפתור("הוסף") או אירועים.נלחץ("כניסה") {
        ר.הוסף(חדשה)
        חדשה ליהוי ""
    }
    ר.צייר(לאו)
    כוותא.כתוב("נותרו: " צרף ר.נותרו())
}
```

Run it and add some tasks, with the button and with Enter. You already have a program
that works.

Check a task, and watch the number at the bottom. Nothing told it to change. It is
counted again in every frame, so it cannot be wrong.

## Step 3: remove finished tasks

A list cannot remove an item from its middle. In [lesson 10](10-lists.md), question 3,
you solved this: build a new list from what stays. Here there are two lists. Add this
to the class:

```text
    מהלך נקה() {
        יהא מטלות ליהוי סדרא מילתא()
        יהא גמורות ליהוי סדרא מנינא()
        יהא נ ליהוי 0
        כל כמה ד נ זוטר דידי.מטלות.מנין() {
            אי לא דידי.גמורות[נ] {
                מטלות.הוסף(דידי.מטלות[נ])
                גמורות.הוסף(לאו)
            }
            נ ליהוי נ אוסיף 1
        }
        דידי.מטלות ליהוי מטלות
        דידי.גמורות ליהוי גמורות
    }
```

&lrm;`מטלות` and `דידי.מטלות` are different here. The first is the new list, a variable of
the method. The second is the field, which receives the new list at the end.

## Step 4: arrange the window

Everything works, so now make it pleasant to use. Replace the window part, from
`יהא חדשה` to the end, with this:

```text
יהא חדשה ליהוי ""
יהא הסתר ליהוי לאו
יהא מידות ליהוי [0]

כוותא.התחל("מטלות", 380, 480)
כוותא.גמיש(300, 300)
כל כמה ד כוותא.פעיל() {
    כוותא.כתוב("מטלות", 26)
    כוותא.שורה([3, 1])
        חדשה ליהוי כוותא.שדה(חדשה)
        אי כוותא.כפתור("הוסף") או אירועים.נלחץ("כניסה") {
            ר.הוסף(חדשה)
            חדשה ליהוי ""
        }
    כוותא.סוף()

    מידות ליהוי כוותא.מידות()
    כוותא.גלילה(מידות[1] בציר 200)
        ר.צייר(הסתר)
    כוותא.סוף()

    הסתר ליהוי כוותא.סימון("להסתיר מה שנגמר", הסתר)
    כוותא.שורה()
        אי כוותא.כפתור("נקה גמורות") {
            ר.נקה()
        }
        כוותא.כתוב("נותרו: " צרף ר.נותרו())
    כוותא.סוף()
}
תא שמע("נותרו: " צרף ר.נותרו())
```

Only one call is new: `כוותא.מידות()` returns a list with the width and height of the
window. Everything except the tasks needs about 200, so the scrolling area gets the
rest. Enlarge the window, and the list grows with it.

Look at how short this is. The class knows what a task list can do, and the window only
arranges and shows it. You changed the whole window in this step without touching the
class.

Compare your program with [examples/16-todo.sugya](../examples/16-todo.sugya) if
something does not work.

## Remember

- Ask first what the program must remember.
- Write and test the data before the window.
- Calculate what you can in every frame, instead of storing it.
- Start with a simple window that works, and improve it.

## Questions

These change your finished program. They get harder.

**1.** Why does `הוסף` check for empty tasks, and not the button?

<details>
<summary>Solution</summary>

There are two ways to add a task, the button and Enter, and there may be more later. A
rule inside the class applies to all of them.

</details>

**2.** Show "הכל נגמר!" when there are tasks and none are left.

<details>
<summary>Solution</summary>

In the last row, replace the line that writes "נותרו" with a choice between two texts:

```text
        אי ר.מטלות.מנין() טפי 0 ובהדי ר.נותרו() שוי 0 {
            כוותא.כתוב("הכל נגמר!")
        } ואי לאו {
            כוותא.כתוב("נותרו: " צרף ר.נותרו())
        }
```

A new line below the row would not be visible, because the scrolling area leaves only
200 for everything else.

Without the first condition, the message would also appear for an empty list.

</details>

**3.** Add the shortcut `"פקודה+d"`, which marks every task as done.

<details>
<summary>Solution</summary>

A method in the class:

```text
    מהלך סיים() {
        יהא נ ליהוי 0
        כל כמה ד נ זוטר דידי.גמורות.מנין() {
            דידי.גמורות[נ] ליהוי אין
            נ אוסיף 1
        }
    }
```

And in the window loop:

```text
    אי אירועים.נלחץ("פקודה+d") {
        ר.סיים()
    }
```

</details>

**4.** Replace the check box "להסתיר מה שנגמר" with a choice of three: all tasks, only
open ones, or only finished ones.

<details>
<summary>Hint</summary>

&lrm;`בחירה` returns 0, 1 or 2. Pass this number to `צייר`. When must a task be shown?

</details>

<details>
<summary>Solution</summary>

In `צייר`, call the parameter `מה`, and change the condition. Choice 1 shows tasks whose
value is 0, and choice 2 shows those whose value is 1:

```text
    מהלך צייר(מה) {
        יהא נ ליהוי 0
        כל כמה ד נ זוטר דידי.מטלות.מנין() {
            אי מה שוי 0 או דידי.גמורות[נ] שוי מה בציר 1 {
                דידי.גמורות[נ] ליהוי כוותא.סימון(דידי.מטלות[נ], דידי.גמורות[נ])
            }
            נ אוסיף 1
        }
    }
```

Replace `יהא הסתר ליהוי לאו` with these two lines:

```text
יהא סוגים ליהוי ["הכל", "פתוחות", "גמורות"]
יהא מה ליהוי 0
```

In the loop, write `ר.צייר(מה)`, and replace the check box with:

```text
    מה ליהוי כוותא.בחירה(סוגים, מה)
```

</details>

## Where to go next

You can now build programs of your own. Some ideas: a timer, a quiz, a game with
several balls, or a drawing program. Tasks are lost when the window closes, because
Sugya cannot save files yet.

- The [examples](../examples) folder has more programs to read and change.
- The [README](../README.md) is the short reference of the whole language.
- [Lesson 17](17-machine.md) shows how Sugya turns a program into instructions for the
  processor.

---

Previous: [Events and moving shapes](15-events.md) | [All lessons](README.md) | Next: [Under the hood](17-machine.md)
