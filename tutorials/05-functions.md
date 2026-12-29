# 5. Functions

**You will learn to** give a piece of work a name, pass values to it, get a result
back, and write a function that calls itself.

You need: conditions and loops from [lesson 4](04-loops.md).

## Step 1: name some work

&lrm;`מהלך` ("a procedure") gives a block a name. The block does not run where you write
it. It runs whenever you **call** it, by writing its name with parentheses:

```text
לשנא דארמית
מהלך קו() {
    תא שמע("----")
}

קו()
תא שמע("שלום")
קו()
```

```text
----
שלום
----
```

One definition, two calls. To change the line everywhere, you change one place.

## Step 2: pass a value

A function is more useful when it can work with different values. The name in its
parentheses is a **parameter**. In each call it receives the value that you pass:

```text
לשנא דארמית
מהלך הצגכפול(נ) {
    תא שמע(נ זימני 2)
}

הצגכפול(5)
הצגכפול(3 אוסיף 4)
```

```text
10
14
```

In the first call `נ` is 5, and in the second it is 7. Separate several parameters
with commas. There can be up to six.

## Step 3: get a result back

&lrm;`הצגכפול` prints its result, so the program cannot use it any further. `הדר`
("return") sends the result back to the place of the call:

```text
לשנא דארמית
מהלך כפול(נ) {
    הדר נ זימני 2
}

יהא א ליהוי כפול(5)
תא שמע(א)
תא שמע(כפול(3) אוסיף 1)
תא שמע(כפול(כפול(3)))
```

```text
10
7
12
```

Think of a call as something that is replaced by its result. In the last line,
`כפול(3)` becomes 6, and `כפול(6)` becomes 12.

Usually it is better to return a result than to print it. The caller can then
decide what to do with it.

## Step 4: `הדר` ends the function

Nothing after `הדר` runs. That makes many functions short. `גדול` returns the
larger of two numbers:

```text
לשנא דארמית
מהלך גדול(א, ב) {
    אי א טפי ב {
        הדר א
    }
    הדר ב
}

תא שמע(גדול(3, 9))
תא שמע(גדול(9, 3))
```

```text
9
9
```

There is no need for `ואי לאו`. The last line is reached only if the first `הדר`
did not run. A function that ends without `הדר` returns 0.

## Step 5: each function has its own variables

Predict the output:

```text
לשנא דארמית
מהלך שנה(נ) {
    נ ליהוי 100
    הדר נ
}

יהא נ ליהוי 5
תא שמע(שנה(נ))
תא שמע(נ)
```

```text
100
5
```

There are two different variables here that happen to have the same name. The call
copies the value 5 into the function's own `נ`, and the function changes only its
copy.

For the same reason, a function cannot see the variables of the main program:

```text
לשנא דארמית
יהא מחיר ליהוי 12
מהלך הצג() {
    תא שמע(מחיר)
}
הצג()
```

```text
קשיא בשורה 4 — משתנה לא מוכר מחיר
```

Pass what the function needs as a parameter. Then the first line of the function
tells you what it depends on.

A simple constant, such as a number, is the exception. It can never change, so
functions may see it:

```text
לשנא דארמית
קבוע דקותבשעה ליהוי 60
מהלך לדקות(שעות) {
    הדר שעות זימני דקותבשעה
}
תא שמע(לדקות(2))
```

```text
120
```

## Step 6: a function that calls itself

The factorial of 4 is 4 × 3 × 2 × 1. You can describe it in terms of itself: it is
4 times the factorial of 3. A function can do the same, which is called
**recursion**. `עצרת` is a factorial:

```text
לשנא דארמית
מהלך עצרת(נ) {
    אי נ זוטר או שוי 1 {
        הדר 1
    }
    הדר נ זימני עצרת(נ בציר 1)
}

תא שמע(עצרת(4))
```

```text
24
```

Each call waits for the one inside it:

```text
עצרת(4)
4 × עצרת(3)
4 × 3 × עצרת(2)
4 × 3 × 2 × עצרת(1)
4 × 3 × 2 × 1 = 24
```

A recursive function always needs two parts: a case that **stops**, here
`נ זוטר או שוי 1`, and a call that comes **closer** to it, here `נ בציר 1`. Without
either of them, it calls itself until the program crashes.

## Common mistake

Passing the wrong number of values. The message says "wrong number of arguments":

```text
לשנא דארמית
מהלך כפול(נ) {
    הדר נ זימני 2
}
תא שמע(כפול(1, 2))
```

```text
קשיא בשורה 5 — מספר ארגומנטים שגוי כפול
```

## Remember

- &lrm;`מהלך` defines, and the name with parentheses calls.
- &lrm;`הדר` returns a value and ends the function.
- A function sees its parameters, its own variables, and simple constants.
- You may call a function above the line that defines it.

## Questions

**1.** What does this print?

```text
לשנא דארמית
מהלך א(נ) {
    אי נ טפי 10 {
        הדר 10
    }
    הדר נ
}
תא שמע(א(7) אוסיף א(50))
```

<details>
<summary>Solution</summary>

```text
17
```

&lrm;`א(7)` is 7, and `א(50)` is 10. The function limits a number to at most 10.

</details>

**2.** Write `ראשוני(נ)`, which returns `אין` if `נ` is a prime number and `לאו`
if not. A prime number is greater than 1, and only 1 and itself divide it. Print
all primes up to 20.

<details>
<summary>Hint</summary>

Try every number from 2 up to `נ`, without `נ` itself. As soon as one divides `נ`,
you know the answer and can return.

</details>

<details>
<summary>Solution</summary>

```text
לשנא דארמית
מהלך ראשוני(נ) {
    יהא מחלק ליהוי 2
    כל כמה ד מחלק זוטר נ {
        אי נ שיורא מחלק שוי 0 {
            הדר לאו
        }
        מחלק אוסיף 1
    }
    הדר נ טפי 1
}

יהא מספר ליהוי 1
כל כמה ד מספר זוטר או שוי 20 {
    אי ראשוני(מספר) {
        תא שמע(מספר)
    }
    מספר אוסיף 1
}
```

```text
2
3
5
7
11
13
17
19
```

&lrm;`הדר נ טפי 1` returns the answer to the comparison, so 1 is not a prime. Notice how
clearly the main loop reads, now that the test has a name.

</details>

**3.** In the Fibonacci sequence 0, 1, 1, 2, 3, 5, ... each number is the sum of the
two before it. Write a recursive `פיבונאצי(נ)`, where `פיבונאצי(0)` is 0 and
`פיבונאצי(1)` is 1, and print `פיבונאצי(10)`.

<details>
<summary>Solution</summary>

```text
לשנא דארמית
מהלך פיבונאצי(נ) {
    אי נ זוטר 2 {
        הדר נ
    }
    הדר פיבונאצי(נ בציר 1) אוסיף פיבונאצי(נ בציר 2)
}
תא שמע(פיבונאצי(10))
```

```text
55
```

There are two calls, so two cases must stop: 0 and 1. For both, the answer is `נ`
itself.

</details>

For a finished program that uses this lesson, see
[examples/05-functions.sugya](../examples/05-functions.sugya).

---

Previous: [Loops](04-loops.md) | [All lessons](README.md) | Next: [Text](06-text.md)
