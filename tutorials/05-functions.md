# 5. Functions

A function gives a name to a piece of work so you can use it again.

```text
לשנא דארמית
מהלך גדול(א, ב) {
    אי א טפי ב {
        הדר א
    }
    הדר ב
}

מהלך עצרת(נ) {
    אי נ זוטר או שוי 1 {
        הדר 1
    }
    הדר נ זימני עצרת(נ בציר 1)
}

מהלך קו() {
    תא שמע("----")
}

תא שמע(גדול(3, 9))
קו()
תא שמע(עצרת(5))
תא שמע(גדול(עצרת(3), 4) אוסיף 1)
```

The file is [examples/05-functions.sugya](examples/05-functions.sugya). Run it:

```sh
./sugya run tutorials/examples/05-functions.sugya
```

It prints:

```text
9
----
120
7
```

## Defining and calling

`מהלך` defines a function with its parameters in parentheses. `הדר` ("return")
ends it and sends back a value. Without `הדר`, it returns 0.

A call can be part of an expression, as in `גדול(3, 9)`, or stand on its own
line like `קו()`, which drops the result.

- A function can take up to six parameters.
- You can call a function before the line that defines it.
- Functions cannot see the main program's variables. Pass what they need.
- Changing a number parameter does not change the caller's variable.

## Recursion

`עצרת` calls itself with a smaller number each time:

```text
עצרת(5) = 5 × עצרת(4) = 5 × 4 × עצרת(3) = ... = 120
```

Every recursive function needs a case that stops. Here it is `נ זוטר או שוי 1`.

## Common mistake

Passing the wrong number of arguments:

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

## Exercise

In the Fibonacci sequence, which starts 0, 1, each number is the sum of the two
before it. Write `פיבונאצי(נ)` and print `פיבונאצי(10)`.

One solution is in [solutions/05-functions.sugya](solutions/05-functions.sugya).

---

Previous: [Loops](04-loops.md) | [All lessons](README.md) | Next: [Text](06-text.md)
