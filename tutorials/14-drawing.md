# 14. Drawing and animation

**You will learn to** draw shapes, make them move, and write a component of your own.

You need: frames from [lesson 12](12-windows.md), and functions from
[lesson 5](05-functions.md).

## Step 1: where is a point?

To draw a shape, you say where it is. Everything is measured from the **middle of the
window**. The first number, `ימה` ("toward the sea", west), says how far to the left,
and the second, `קדימה` ("forward"), how far up. The unit is about one pixel.

| | Positive | Zero | Negative |
|---|---|---|---|
| `ימה` | left | middle | right |
| `קדימה` | up | middle | down |

```text
               קדימה
                 ▲
     ● (100, 50) │
                 │
ימה ◀────────── (0, 0) ──────────
                 │
                 │   ● (-80, -50)
```

So (100, 50) is to the left of the middle and above it. For right and down, write a
negative number: `בציר 80`. This window is 400 wide and 240 high, so its sides are 200
from the middle, and its top and bottom are 120 from it.

```text
לשנא דארמית
אייתי כוותא

כוותא.התחל("צורות", 400, 240)
כל כמה ד כוותא.פעיל() {
    כוותא.מלבן(100, 50, 120, 60)
    כוותא.עיגול(בציר 80, 50, 30)
    כוותא.קו(160, בציר 60, בציר 160, בציר 60, 4)
}
```

| Shape | Values |
|---|---|
| `כוותא.מלבן` | `ימה`, `קדימה`, width, height |
| `כוותא.מעוגל` | the same, and the radius of the round corners |
| `כוותא.עיגול` | `ימה`, `קדימה`, radius |
| `כוותא.קו` | `ימה` and `קדימה` of one end, the same of the other end, thickness |

The position is always the **center** of the shape, for a rectangle too.

Change the numbers before you go on, until you can place a shape where you want it.
For example, put the circle in the bottom right corner.

## Step 2: color

&lrm;`כוותא.צבע(red, green, blue)` picks a color for everything that you draw **after** it.
Each number goes from 0 (none) to 255 (full). So `(255, 0, 0)` is red, `(0, 0, 0)` is
black, and `(255, 255, 255)` is white:

```text
לשנא דארמית
אייתי כוותא

כוותא.התחל("דגל", 400, 240)
כל כמה ד כוותא.פעיל() {
    כוותא.צבע(46, 160, 90)
    כוותא.מלבן(0, 0, 200, 120)
    כוותא.צבע(255, 255, 255)
    כוותא.עיגול(0, 0, 40)
}
```

Later shapes cover earlier ones, like paper on a table. What would you see if the two
shapes changed places? Only the green rectangle, because it would cover the circle.

## Step 3: movement

A film is many still pictures, each a little different. You already draw the whole
window in every frame, so you only have to change a variable between frames:

```text
לשנא דארמית
אייתי כוותא
יהא מקום ליהוי 180

כוותא.התחל("כדור", 400, 240)
כוותא.הנפש(60)
כל כמה ד כוותא.פעיל() {
    מקום בציר 3
    כוותא.צבע(230, 80, 60)
    כוותא.עיגול(מקום, 0, 20)
}
```

Until now, `פעיל` waited for the user. `כוותא.הנפש(60)` ("animate") tells it to
continue 60 times a second, even if nothing happens. The ball starts at
the left side, and `מקום` ("place") becomes 3 smaller in every frame, so it moves to the
right. How far does it move in a second? 180.

## Step 4: change direction

The ball leaves the window and never returns. To make it bounce, the 3 has to become a
variable, because the direction must change at each side. `צעד` is a step:

```text
לשנא דארמית
אייתי כוותא
יהא מקום ליהוי 180
יהא צעד ליהוי בציר 3

כוותא.התחל("כדור", 400, 240)
כוותא.הנפש(60)
כל כמה ד כוותא.פעיל() {
    מקום אוסיף צעד
    אי מקום זוטר בציר 180 {
        צעד ליהוי 3
    }
    אי מקום טפי 180 {
        צעד ליהוי בציר 3
    }
    כוותא.צבע(230, 80, 60)
    כוותא.עיגול(מקום, 0, 20)
}
```

The sides are 200 from the middle, so why 180? `מקום` is the center of the ball. Its edge
is 20 further, so it touches the side when the center is at 180.

To do something at a certain **time**, use `כוותא.זמן()`. It returns how many
thousandths of a second have passed since the window opened, so
`כוותא.זמן() פליג 1000` is the number of full seconds.

## Step 5: draw between components

Fixed positions do not go well with buttons and text, which find their own place.
`כוותא.שטח(height)` ("area") solves this. It keeps an empty area, just like a
component, and returns where it is: a list with its `ימה`, `קדימה`, width and height,
just as `כוותא.מלבן` needs them.

```text
לשנא דארמית
אייתי כוותא
יהא ש ליהוי [0]

כוותא.התחל("שטח", 400, 240)
כוותא.גמיש(200, 200)
כל כמה ד כוותא.פעיל() {
    כוותא.כתוב("מעל")
    ש ליהוי כוותא.שטח(50)
    כוותא.צבע(41, 103, 205)
    כוותא.מלבן(ש[0], ש[1], ש[2], ש[3])
    כוותא.צבע(0, 0, 0)
    כוותא.כתוב("מתחת")
}
```

Resize the window. The rectangle follows, because all of its values come from `ש`.
The color is set back to black at the end, because it applies to text as well.

## Step 6: your own component

Put an area and some shapes in a function, and you have a new component. This one is a
progress bar (`התקדמות`), which shows how much of a whole is done:

```text
לשנא דארמית
אייתי כוותא
מהלך התקדמות(חלק, כולל) {
    יהא ש ליהוי כוותא.שטח(20)
    יהא מלא ליהוי ש[2] זימני חלק פליג כולל
    כוותא.צבע(225, 230, 238)
    כוותא.מעוגל(ש[0], ש[1], ש[2], ש[3], 10)
    כוותא.צבע(46, 160, 90)
    כוותא.מעוגל(ש[0] אוסיף (ש[2] בציר מלא) פליג 2, ש[1], מלא, ש[3], 10)
    כוותא.צבע(0, 0, 0)
    הדר כוותא.נלחץ(ש[0], ש[1], ש[2], ש[3])
}

יהא נעשו ליהוי 3
כוותא.התחל("התקדמות", 400, 200)
כל כמה ד כוותא.פעיל() {
    כוותא.כתוב("נעשו " צרף נעשו צרף " מתוך 10")
    אי התקדמות(נעשו, 10) {
        נעשו ליהוי 1
    }
    אי כוותא.כפתור("עוד") ובהדי נעשו זוטר 10 {
        נעשו אוסיף 1
    }
}
```

It does the same three things as every component:

1. Keep an area.
2. Draw in it, from the values it was given.
3. Return what happened. `כוותא.נלחץ` tells whether an area was just clicked, so here
   a click on the bar starts over.

The green part has a width of `ש[2] זימני חלק פליג כולל`, which is stored in `מלא`
("full"). Multiply first! With `חלק פליג כולל` first, 3 divided by 10 would be 0, because
division drops the fraction.

The bar should fill from the left side. With the same center as the gray part, the green
part would be in the middle, with an equal space on both sides. Together the two spaces
are `ש[2] בציר מלא`. Moving it to the left by half of that brings it to the side.

## Remember

- Positions count from the middle of the window: `ימה` to the left, and `קדימה` up.
- The position of a shape is its center.
- &lrm;`צבע` applies to everything after it, and later shapes cover earlier ones.
- Movement is a variable that changes a little in each frame, after `הנפש`.
- Your own component is a function with `שטח`, shapes, and a result.

## Questions

**1.** A circle is at (100, 0). In every frame, the program does `ימה בציר 2` and
`קדימה אוסיף 1`. In which direction does it move, and where is it after 50 frames?

<details>
<summary>Solution</summary>

To the right, because `ימה` counts to the left and becomes smaller, and up. After 50
frames it is at (0, 50), straight above the middle.

</details>

**2.** Change step 4 so that the ball also moves up and down, and bounces off all four
sides.

<details>
<summary>Solution</summary>

```text
לשנא דארמית
אייתי כוותא
יהא ימה ליהוי 180
יהא קדימה ליהוי 60
יהא צעד ליהוי בציר 3
יהא עליה ליהוי בציר 2

כוותא.התחל("כדור", 400, 240)
כוותא.הנפש(60)
כל כמה ד כוותא.פעיל() {
    ימה אוסיף צעד
    קדימה אוסיף עליה
    אי ימה טפי 180 {
        צעד ליהוי בציר 3
    }
    אי ימה זוטר בציר 180 {
        צעד ליהוי 3
    }
    אי קדימה טפי 100 {
        עליה ליהוי בציר 2
    }
    אי קדימה זוטר בציר 100 {
        עליה ליהוי 2
    }
    כוותא.צבע(230, 80, 60)
    כוותא.עיגול(ימה, קדימה, 20)
}
```

The top and bottom are 120 from the middle, so the center stops at 100. The two directions do not know about each other. Together they make a diagonal.

</details>

**3.** Draw a traffic light with three circles, one below the other. One is lit at a
time, and it changes every second: red, green, yellow. Write one function that draws a
light, and call it three times.

<details>
<summary>Hint</summary>

The remainder after dividing the seconds by 3 is 0, 1, 2, 0, 1, 2, and so on.

</details>

<details>
<summary>Solution</summary>

```text
לשנא דארמית
אייתי כוותא
מהלך אור(דולק, אדום, ירוק, כחול) {
    יהא ש ליהוי כוותא.שטח(80)
    אי דולק {
        כוותא.צבע(אדום, ירוק, כחול)
    } ואי לאו {
        כוותא.צבע(70, 75, 85)
    }
    כוותא.עיגול(ש[0], ש[1], 36)
    כוותא.צבע(0, 0, 0)
}

יהא שלב ליהוי 0
כוותא.התחל("רמזור", 160, 320)
כוותא.הנפש(10)
כל כמה ד כוותא.פעיל() {
    שלב ליהוי כוותא.זמן() פליג 1000 שיורא 3
    אור(שלב שוי 0, 220, 50, 40)
    אור(שלב שוי 2, 240, 190, 40)
    אור(שלב שוי 1, 46, 160, 90)
}
```

The light in the middle is yellow, but it comes last, so it has step 2. The first
two numbers of the area are its center, so the circle can use them as they are.

</details>

For a finished program that uses this lesson, see
[examples/14-drawing.sugya](../examples/14-drawing.sugya). For a small game, see
[examples/ball.sugya](../examples/ball.sugya).

---

Previous: [Layout and components](13-layout.md) | [All lessons](README.md) | Next: [Events and moving shapes](15-events.md)
