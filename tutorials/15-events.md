# 15. Events and moving shapes

**You will learn to** react to keys and the mouse, and use shapes that stay in the
window by themselves.

You need: positions and frames from [lesson 14](14-drawing.md), and objects from
[lesson 7](07-classes.md).

## Step 1: shapes that stay

In the last lesson you drew the ball again in every frame. There is another way.
`עיגול`, without `כוותא.` before it, is a class. Create an object from it once, and the
window draws it in every frame:

```text
לשנא דארמית
אייתי כוותא

יהא כדור ליהוי עיגול(0, 0, 20)
כדור.צבע(230, 80, 60)

כוותא.התחל("כדור", 400, 300)
כל כמה ד כוותא.פעיל() {
}
```

The loop is empty, and still there is a ball, exactly in the middle.

Positions are the same as in drawing: from the middle of the window, `ימה` to the left and
`קדימה` up, to the center of the shape.

| Shape | Values |
|---|---|
| `עיגול` | `ימה`, `קדימה`, radius |
| `מלבן` | `ימה`, `קדימה`, width, height |
| `כיתוב` | text, `ימה`, `קדימה`, size |
| `תמונה` | image file, `ימה`, `קדימה`, width, height |

Which way should you use? For things that move or can be clicked, an object is easier,
because it remembers its place. For a drawing that depends on other values, such as the
progress bar, drawing it in every frame is easier.

## Step 2: move a shape

&lrm;`ימה` and `קדימה` are fields of the shape. Change them, and it moves:

```text
לשנא דארמית
אייתי כוותא
יהא כדור ליהוי עיגול(0, 0, 20)

כוותא.התחל("כדור", 400, 300)
כל כמה ד כוותא.פעיל() {
    אי כוותא.כפתור("למעלה") {
        כדור.קדימה אוסיף 10
    }
    אי כוותא.כפתור("ימינה") {
        כדור.ימה בציר 10
    }
}
```

&lrm;`ימה` counts to the left, so to go right you subtract. To send a shape back to the
middle, set both fields to 0.

## Step 3: a key was pressed

&lrm;`אייתי אירועים` ("bring events") imports the keyboard and the mouse.
`אירועים.נלחץ(key)` is true once, when a key goes down. You already know a question of
this kind: it is like `כפתור`.

```text
לשנא דארמית
אייתי כוותא
אייתי אירועים
יהא כדור ליהוי עיגול(0, 0, 20)

כוותא.התחל("כדור", 400, 300)
כל כמה ד כוותא.פעיל() {
    אי אירועים.נלחץ("מעלה") {
        כדור.קדימה אוסיף 10
    }
    אי אירועים.נלחץ("רווח") {
        כדור.קדימה ליהוי 0
    }
}
```

The arrows are `ימין`, `שמאל`, `מעלה` and `מטה`. Other keys are `רווח` (space),
`כניסה` (Enter), `ביטול` (Escape), `מחיקה` (Backspace), and Latin letters and digits
such as `"a"`. `"פקודה+s"` is a shortcut: with Command on a Mac, and with Control on
other systems.

## Step 4: a key is held

The ball now jumps once for each press. In a game it should glide as long as the key is
down. For that there are two new parts:

```text
לשנא דארמית
אייתי כוותא
אייתי אירועים
יהא כדור ליהוי עיגול(0, 0, 20)

כוותא.התחל("כדור", 400, 300)
כל כמה ד כוותא.פעיל() {
    כל כמה ש אירועים.לחוץ("מעלה") {
        כדור.קדימה אוסיף 4
    }
    כל כמה ש אירועים.לחוץ("מטה") {
        כדור.קדימה בציר 4
    }
    כל כמה ש אירועים.לחוץ("שמאל") {
        כדור.ימה אוסיף 4
    }
    כל כמה ש אירועים.לחוץ("ימין") {
        כדור.ימה בציר 4
    }
}
```

- &lrm;`אירועים.לחוץ(key)` is true the whole time that the key is held.
- &lrm;`כל כמה ש` also means "as long as", but its block runs **once in every frame**, not
  over and over within one frame.

Why can `כל כמה ד` not be used here? It would repeat its block without leaving it. The
window would never be drawn, and could not even notice that you let go of the key. The
compiler stops you if you mix them up.

While a key is held there are 60 frames a second, even without `כוותא.הנפש`. Hold two
arrows together. The ball moves diagonally, because the blocks do not depend on each
other.

## Step 5: click on a shape

A shape has a method `נלחץ()`, which tells whether it was just clicked. With it, and a
`כיתוב` for the score, you have a small game:

```text
לשנא דארמית
אייתי כוותא
יהא מטרה ליהוי מלבן(0, 0, 50, 50)
יהא ניקוד ליהוי כיתוב("ניקוד: 0", 0, 120, 18)
יהא נקודות ליהוי 0
מטרה.צבע(46, 160, 90)

כוותא.התחל("משחק", 400, 300)
כל כמה ד כוותא.פעיל() {
    אי מטרה.נלחץ() {
        נקודות אוסיף 1
        ניקוד.תוכן ליהוי "ניקוד: " צרף נקודות
        מטרה.ימה ליהוי נקודות זימני 70 שיורא 300 בציר 150
    }
}
```

After each click, the target (`מטרה`) moves to another place. The remainder is between 0
and 299, so after subtracting 150, `ימה` is between -150 and 149. That is always inside
the window, which reaches 200 to each side of the middle.

Notice `ניקוד.תוכן ליהוי ...`. An object remembers its content, so you must change it
when the score changes. With `כוותא.כתוב` in the loop, you would not need to. That is
the price of shapes that stay.

The other fields can change too: `רדיוס`, `רוחב`, `גובה` and `גודל`. Set `מוצג` to 0 to hide a shape. `הסר()` removes it for good.

## Step 6: the mouse

| Call | Meaning |
|---|---|
| `אירועים.ימה()`, `אירועים.קדימה()` | where the mouse is |
| `אירועים.זז()` | it just moved |
| `אירועים.קליק()` | it was just clicked, anywhere |
| `אירועים.עכבר()` | its button is held |

This leaves a dot wherever you click:

```text
לשנא דארמית
אייתי כוותא
אייתי אירועים
יהא נקודות ליהוי סדרא עיגול()

כוותא.התחל("נקודות", 400, 300)
כל כמה ד כוותא.פעיל() {
    אי אירועים.קליק() {
        נקודות.הוסף(עיגול(אירועים.ימה(), אירועים.קדימה(), 6))
    }
    כוותא.כתוב("נקודות: " צרף נקודות.מנין())
}
```

The mouse counts from the middle too, so its position can be given to a shape as it is.

## Remember

- &lrm;`עיגול(...)` creates a shape that stays, and `כוותא.עיגול(...)` draws for one frame.
- Shapes, drawing and the mouse all count from the middle of the window.
- &lrm;`נלחץ` is one moment: use it for actions. `לחוץ` lasts: use it for movement.
- In the window loop, use `כל כמה ש` for as long as something is held.

There is also `אירועים.שוחרר(key)`, when a key comes up, and `אירועים.הוקלד()`, the
text that was just typed.

## Questions

**1.** Choose `נלחץ` or `לחוץ` for each: a car that accelerates, opening a menu, a shot
for each press of the space bar, and a character that walks.

<details>
<summary>Solution</summary>

The car and the walking character need `לחוץ`, because they continue as long as the key
is down. The menu and the shot need `נלחץ`. With `לחוץ`, the menu would open and close 60
times a second.

</details>

**2.** Make a dot that follows the mouse. It is larger while the mouse button is held,
and each click switches its color between black and red.

<details>
<summary>Hint</summary>

Set the normal size in every frame, and then change it only if the button is held.

</details>

<details>
<summary>Solution</summary>

```text
לשנא דארמית
אייתי כוותא
אייתי אירועים

יהא נקודה ליהוי עיגול(0, 0, 12)
יהא צבע ליהוי 0

כוותא.התחל("עכבר", 400, 300)
כל כמה ד כוותא.פעיל() {
    אי אירועים.זז() {
        נקודה.ימה ליהוי אירועים.ימה()
        נקודה.קדימה ליהוי אירועים.קדימה()
    }
    אי אירועים.קליק() {
        צבע ליהוי 255 בציר צבע
        נקודה.צבע(צבע, 0, 0)
    }
    נקודה.רדיוס ליהוי 12
    כל כמה ש אירועים.עכבר() {
        נקודה.רדיוס ליהוי 24
    }
}
```

&lrm;`255 בציר צבע` turns 0 into 255 and 255 into 0. The dot takes
its place directly from the mouse.

</details>

**3.** In step 4 the ball can leave the window. Keep it inside.

<details>
<summary>Hint</summary>

The window is 400 wide, so its side is 200 from the middle. How large may `ימה` be before
the edge of the ball, which has a radius of 20, touches it?

</details>

<details>
<summary>Solution</summary>

The center may be at most 200 - 20 = 180 to each side. The window is 300 high, so up and
down the limit is 150 - 20 = 130. The ball moves 4 at a time, so it stops at 128, the last
step before 130. Add a condition to each block:

```text
לשנא דארמית
אייתי כוותא
אייתי אירועים
יהא כדור ליהוי עיגול(0, 0, 20)

כוותא.התחל("כדור", 400, 300)
כל כמה ד כוותא.פעיל() {
    כל כמה ש אירועים.לחוץ("מעלה") ובהדי כדור.קדימה זוטר 128 {
        כדור.קדימה אוסיף 4
    }
    כל כמה ש אירועים.לחוץ("מטה") ובהדי כדור.קדימה טפי בציר 128 {
        כדור.קדימה בציר 4
    }
    כל כמה ש אירועים.לחוץ("שמאל") ובהדי כדור.ימה זוטר 180 {
        כדור.ימה אוסיף 4
    }
    כל כמה ש אירועים.לחוץ("ימין") ובהדי כדור.ימה טפי בציר 180 {
        כדור.ימה בציר 4
    }
}
```

</details>

For a finished program that uses this lesson, see
[examples/15-events.sugya](../examples/15-events.sugya).

---

Previous: [Drawing and animation](14-drawing.md) | [All lessons](README.md) | Next: [Project: a to-do list](16-todo.md)
