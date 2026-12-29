# 12. Windows

**You will learn to** open a window, show text in it, and react to buttons and text
fields.

You need: loops, conditions and text. On Linux, windows also need GTK 3. On Debian or
Ubuntu, install it with `sudo apt install libgtk-3-dev pkg-config`.

## Step 1: an empty window

```text
לשנא דארמית
אייתי כוותא

כוותא.התחל("החלון שלי", 320, 220)
כל כמה ד כוותא.פעיל() {
}
תא שמע("להתראות")
```

Run it. An empty window opens. Close it, and Terminal shows `להתראות`.

- &lrm;**`אייתי כוותא`** ("bring a window") makes windows available. It must be at the
  top, right after the first line. From then on `כוותא` is an object with methods.
- &lrm;**`כוותא.התחל(title, width, height)`** opens the window. Call it once.
- &lrm;**`כוותא.פעיל()`** ("active") waits until something happens, such as a click or a
  key. It returns true as long as the window is open.

So the loop runs until the user closes the window, and then the program continues
below it. Every window program has this shape.

## Step 2: text in the window

The body of the loop describes what is in the window, from top to bottom:

```text
לשנא דארמית
אייתי כוותא

כוותא.התחל("החלון שלי", 320, 220)
כל כמה ד כוותא.פעיל() {
    כוותא.כתוב("שלום")
    כוותא.כתוב("אותיות גדולות", 26)
}
```

&lrm;`כוותא.כתוב` ("write") puts text in the window. The second value is optional, and is
the size of the letters. It takes only text, so join a number to text first:
`"" צרף מנין`.

Now an important question. The loop runs again and again, so why is `שלום` not there
many times? Because each round begins with an empty window and draws everything
from the beginning. One round is called a **frame**.

## Step 3: a button

A button both draws itself and answers a question: was I just clicked? That is why it
belongs in an `אי`:

```text
לשנא דארמית
אייתי כוותא
יהא מנין ליהוי 0

כוותא.התחל("מונה", 320, 220)
כל כמה ד כוותא.פעיל() {
    כוותא.כתוב("מנין: " צרף מנין)
    אי כוותא.כפתור("אוסיף") {
        מנין אוסיף 1
    }
}
```

Click a few times. The block runs once for each click. Here is what happens:

1. You click, and `כפתור` returns true.
2. The block changes `מנין` from 0 to 1.
3. The window is drawn again, and `כתוב` now shows 1.

Notice what you did **not** do. You never told the window to change its text. You
changed a variable, and the window always shows the current variables. This is the
most important idea in all the lessons about windows:

> The variables are the truth. The window only shows them.

&lrm;`יהא מנין` is above the loop, and it has to be. What would happen if you could set it
to 0 inside? Every frame would forget the clicks.

## Step 4: something that appears

If everything is drawn again in every frame, then hiding something is easy: do not
draw it. An `אי` is enough:

```text
לשנא דארמית
אייתי כוותא
יהא גלוי ליהוי לאו

כוותא.התחל("סוד", 320, 220)
כל כמה ד כוותא.פעיל() {
    אי כוותא.כפתור("הצג או הסתר") {
        גלוי ליהוי לא גלוי
    }
    אי גלוי {
        כוותא.כתוב("הנה הסוד", 22)
    }
}
```

&lrm;`גלוי` ("visible") is true or false, and `לא גלוי` turns it around.

Compare the two `אי`. The first asks what **just happened**, and is true for a
moment. The second asks how things **are**, and stays true. A common mistake is to
put `כתוב` directly in the block of the button. The text would then disappear almost
at once.

## Step 5: a text field

```text
לשנא דארמית
אייתי כוותא
יהא שם ליהוי ""

כוותא.התחל("ברכות", 320, 220)
כל כמה ד כוותא.פעיל() {
    כוותא.כתוב("מה שמך?")
    שם ליהוי כוותא.שדה(שם)
    אי שם שאני "" {
        כוותא.כתוב("שלום " צרף שם, 22)
    }
}
תא שמע("להתראות " צרף שם)
```

Type in the field, and the greeting follows every letter.

Look at `שם ליהוי כוותא.שדה(שם)`. The name is there twice, for two reasons:

- In the parentheses, you **give** the field the text that it should show.
- On the left, you **store** the text that it returns after the user typed.

The field itself remembers nothing. Try it: delete `שם ליהוי` and run it again. You
type, but the field stays empty, because every frame tells it to show `""`.

After the loop, the variables are still there, so the last line can use the name.

## Common mistakes

Forgetting the import:

```text
לשנא דארמית
כוותא.התחל("א", 300, 200)
```

The compiler tells you to add `אייתי כוותא`.

Using `בעי()` in the loop. It waits for the keyboard in **Terminal**, and until you
answer there, the window is frozen. In a window, use a field.

## Remember

- Import, open, loop while `כוותא.פעיל()`.
- Each frame draws the whole window from the variables.
- &lrm;`כפתור` is true for the moment of the click. To remember it, change a variable.
- Give a field its text, and store what it returns.

## Questions

**1.** What is wrong with this program? What does the user see?

```text
לשנא דארמית
אייתי כוותא
כוותא.התחל("א", 300, 200)
כל כמה ד כוותא.פעיל() {
    אי כוותא.כפתור("ברכה") {
        כוותא.כתוב("שלום")
    }
}
```

<details>
<summary>Solution</summary>

The greeting is drawn only in the frame of the click, so it disappears immediately,
and may never be visible. Remember the click in a variable, as in step 4.

</details>

**2.** Write a counter with two buttons, one that adds 1 and one that subtracts 1. It
must not go below zero. When it is exactly 10, show an extra line.

<details>
<summary>Solution</summary>

```text
לשנא דארמית
אייתי כוותא
יהא מנין ליהוי 0

כוותא.התחל("מונה", 300, 200)
כל כמה ד כוותא.פעיל() {
    כוותא.כתוב("מנין: " צרף מנין, 26)
    אי כוותא.כפתור("אוסיף") {
        מנין אוסיף 1
    }
    אי כוותא.כפתור("בציר") ובהדי מנין טפי 0 {
        מנין בציר 1
    }
    אי מנין שוי 10 {
        כוותא.כתוב("עשר!")
    }
}
```

Write the button **before** `ובהדי`. In `מנין טפי 0 ובהדי כוותא.כפתור("בציר")`, the
right side is skipped when the count is 0, as you saw in
[lesson 3](03-conditions.md). The button would then not be drawn at all.

</details>

**3.** Write a window with a field for a password. Below it, show "קצרה מדי" as long as
it has fewer than 6 characters. Otherwise show a button. A click on the button shows
"נשמר", which disappears when the user changes the password again.

<details>
<summary>Hint</summary>

Store the password that was saved in a second variable, and compare.

</details>

<details>
<summary>Solution</summary>

```text
לשנא דארמית
אייתי כוותא
יהא סיסמה ליהוי ""
יהא שמורה ליהוי ""

כוותא.התחל("סיסמה", 320, 220)
כל כמה ד כוותא.פעיל() {
    סיסמה ליהוי כוותא.שדה(סיסמה)
    אי סיסמה.מנין() זוטר 6 {
        כוותא.כתוב("קצרה מדי")
    } ואי לאו {
        אי כוותא.כפתור("שמור") {
            שמורה ליהוי סיסמה
        }
        אי סיסמה שוי שמורה {
            כוותא.כתוב("נשמר")
        }
    }
}
```

There is no code that hides "נשמר". The comparison becomes false by itself when the
password changes.

</details>

For a finished program that uses this lesson, see
[examples/12-windows.sugya](../examples/12-windows.sugya).

---

Previous: [Project: a small shop](11-project.md) | [All lessons](README.md) | Next: [Layout and components](13-layout.md)
