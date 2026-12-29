# 8. Sharing objects and memory

**You will learn** what happens when two variables hold the same object, how to
make a real copy, and when an object's memory is freed.

You need: classes from [lesson 7](07-classes.md).

## Step 1: numbers are copied

Start with something you know:

```text
לשנא דארמית
יהא א ליהוי 1
יהא ב ליהוי א
ב אוסיף 1
תא שמע(א)
תא שמע(ב)
```

```text
1
2
```

&lrm;`ב` received a copy of the number, so `א` is still 1.

## Step 2: objects are shared

Now do the same with an object. `מונה` is a counter with one field, `ערך`
("value"). Predict what the program prints:

```text
לשנא דארמית
מינא מונה(מנינא ערך) {
}

יהא א ליהוי מונה(1)
יהא ב ליהוי א
ב.ערך אוסיף 1
תא שמע(א.ערך)
תא שמע(ב.ערך)
```

```text
2
2
```

Most people expect 1 and 2. But a variable does not contain the object. It
contains a **reference**, which tells where the object is. Line 6 copies the
reference, so both names lead to one counter:

```text
א ──┐
    ├──▶ ערך = 1
ב ──┘
```

How can you know how many objects there are? Count how often the class is called.
Here `מונה(...)` appears once, so there is one counter.

## Step 3: a change or a new object?

These two lines look alike, but do very different things:

- &lrm;`ב.ערך ליהוי 100` changes **the object**. Everyone who shares it sees this.
- &lrm;`ב ליהוי מונה(100)` changes **the variable**. It now leads to another object.

```text
לשנא דארמית
מינא מונה(מנינא ערך) {
}

יהא א ליהוי מונה(1)
יהא ב ליהוי א
ב ליהוי מונה(100)
ב.ערך אוסיף 1
תא שמע(א.ערך)
תא שמע(ב.ערך)
```

```text
1
101
```

```text
א ─────▶ ערך = 1
ב ─────▶ ערך = 101
```

## Step 4: functions share too

Passing an object to a function copies the reference, not the object. So a function
can change an object of its caller. Compare this with step 5 of
[lesson 5](05-functions.md), where changing a number had no effect outside:

```text
לשנא דארמית
מינא מונה(מנינא ערך) {
}

מהלך נקה(מונה מ) {
    מ.ערך ליהוי 0
}

יהא א ליהוי מונה(7)
נקה(א)
תא שמע(א.ערך)
```

```text
0
```

This is often what you want. But when an object changes and you do not know why, ask
who else has a reference to it.

## Step 5: who cleans up?

Every object takes up memory. Sugya counts the references to each object, and when
nobody refers to it any more, it frees the memory. You never do this yourself, but
you can watch. Save the program from step 3 and run it like this:

```sh
SUGYA_TRACE=1 ./sugya run practice.sugya
```

The real output has addresses that differ in every run. With `A` and `B` in their
place, the steps are:

| Trace | Reason |
|---|---|
| `new A refs=1` | `א ליהוי מונה(1)` |
| `retain A refs=2` | `ב ליהוי א`: a second reference |
| `new B refs=1` | `מונה(100)` |
| `release A refs=1` | `ב` no longer refers to `A` |
| `release A refs=0` | the program ends: `A` is freed |
| `release B refs=0` | the program ends: `B` is freed |

Every `new` should have a `release` with `refs=0` in the end.

## Remember

- Assigning a number copies it. Assigning an object shares it.
- Calling the class is the only way to get another object.
- A function can change the objects that it receives.
- Memory is freed when the last reference is gone.

Text is shared as well, but it can never change, so you will not notice.

## Questions

**1.** How many objects does this create, and what does it print?

```text
לשנא דארמית
מינא מונה(מנינא ערך) {
}
יהא א ליהוי מונה(1)
יהא ב ליהוי מונה(1)
יהא ג ליהוי ב
ג.ערך ליהוי 5
ב ליהוי א
תא שמע(א.ערך)
תא שמע(ב.ערך)
תא שמע(ג.ערך)
```

<details>
<summary>Solution</summary>

Two objects, because the class is called twice.

```text
1
1
5
```

&lrm;`ג` shares the second object, and changes it to 5. Then `ב` moves to the first
object, but `ג` stays with the second.

</details>

**2.** Add a method `העתק()` to `מונה` that returns an independent copy. Show that
changing the copy leaves the original alone.

<details>
<summary>Hint</summary>

Only calling the class creates an object. A method that returns a counter has the
class name before its own name: `מהלך מונה העתק()`.

</details>

<details>
<summary>Solution</summary>

```text
לשנא דארמית
מינא מונה(מנינא ערך) {
    מהלך מונה העתק() {
        הדר מונה(דידי.ערך)
    }
}
יהא א ליהוי מונה(5)
יהא ב ליהוי א.העתק()
ב.ערך ליהוי 9
תא שמע(א.ערך)
תא שמע(ב.ערך)
```

```text
5
9
```

The new object receives the **number** from the old one, and numbers are copied.

</details>

**3.** This function should replace a counter with a new one, but it does not work.
Why does it print 7, and how can you correct it?

```text
לשנא דארמית
מינא מונה(מנינא ערך) {
}
מהלך החלף(מונה מ) {
    מ ליהוי מונה(0)
}
יהא א ליהוי מונה(7)
החלף(א)
תא שמע(א.ערך)
```

<details>
<summary>Solution</summary>

&lrm;`מ` is the function's own variable. `מ ליהוי מונה(0)` makes it lead to a new object,
but `א` still leads to the old one. Change the object instead:

```text
לשנא דארמית
מינא מונה(מנינא ערך) {
}
מהלך החלף(מונה מ) {
    מ.ערך ליהוי 0
}
יהא א ליהוי מונה(7)
החלף(א)
תא שמע(א.ערך)
```

```text
0
```

</details>

For a finished program that uses this lesson, see
[examples/08-sharing.sugya](../examples/08-sharing.sugya).

---

Previous: [Classes](07-classes.md) | [All lessons](README.md) | Next: [Objects inside objects](09-nested.md)
