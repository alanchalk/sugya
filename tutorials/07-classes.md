# 7. Classes

**You will learn to** keep values that belong together in one object, and give
that object its own functions.

You need: functions and types from [lesson 6](06-text.md).

## Step 1: the problem

Suppose that a program manages bank accounts. Each has an owner (`בעלים`) and a
balance (`יתרה`). With what you know, two accounts need four variables:

```text
יהא בעלים1 ליהוי "רבא"
יהא יתרה1 ליהוי 100
יהא בעלים2 ליהוי "אביי"
יהא יתרה2 ליהוי 20
```

Nothing says that the first two belong together, and every function needs both. A
**class** solves this. It describes a new kind of value that has several parts.

## Step 2: describe it, then create it

```text
לשנא דארמית
מינא חשבון(מילתא בעלים, מנינא יתרה) {
}

יהא א ליהוי חשבון("רבא", 100)
יהא ב ליהוי חשבון("אביי", 20)
תא שמע(א.בעלים)
תא שמע(ב.יתרה)
```

```text
רבא
20
```

&lrm;`מינא` ("a kind") describes what every account (`חשבון`) has. These parts are its
**fields**, and every field needs a type: `מילתא` for text or `מנינא` for a number.

The class is only a form. `חשבון("רבא", 100)` fills one in, and gives you an
**object**. Pass one value for each field, in the same order. Then a dot reaches
into the object: `א.בעלים` is "the owner of א".

## Step 3: change a field

A field works like a variable:

```text
לשנא דארמית
מינא חשבון(מילתא בעלים, מנינא יתרה) {
}

יהא א ליהוי חשבון("רבא", 100)
יהא ב ליהוי חשבון("אביי", 20)
א.יתרה ליהוי 150
א.יתרה אוסיף 5
תא שמע(א.יתרה)
תא שמע(ב.יתרה)
```

```text
155
20
```

Each object has its own fields, so changing `א` leaves `ב` as it was.

## Step 4: methods

You already know methods from text, such as `שם.מנין()`. Now write one. It is a
function inside the class. `הפקד` means "deposit":

```text
לשנא דארמית
מינא חשבון(מילתא בעלים, מנינא יתרה) {
    מהלך הפקד(סכום) {
        דידי.יתרה אוסיף סכום
    }
}

יהא א ליהוי חשבון("רבא", 100)
יהא ב ליהוי חשבון("אביי", 20)
א.הפקד(50)
ב.הפקד(1)
תא שמע(א.יתרה)
תא שמע(ב.יתרה)
```

```text
150
21
```

There is one method but two accounts. How does it know which one to change? In a
method, `דידי` ("mine") is the object before the dot. In `א.הפקד(50)` it is `א`, and
in `ב.הפקד(1)` it is `ב`.

Always write `דידי.` before a field. `יתרה` alone would be an ordinary variable,
which does not exist here.

## Step 5: let the object protect itself

Why write `א.הפקד(50)` when `א.יתרה אוסיף 50` does the same? Because a method can
have rules. `משוך` ("withdraw") refuses to take more than there is, and returns
whether it succeeded:

```text
לשנא דארמית
מינא חשבון(מילתא בעלים, מנינא יתרה) {
    מהלך משוך(סכום) {
        אי סכום טפי דידי.יתרה {
            הדר לאו
        }
        דידי.יתרה בציר סכום
        הדר אין
    }

    מהלך מילתא תאר() {
        הדר דידי.בעלים צרף ": " צרף דידי.יתרה
    }
}

יהא ב ליהוי חשבון("אביי", 20)
אי לא ב.משוך(70) {
    תא שמע("אין מספיק כסף")
}
ב.משוך(5)
תא שמע(ב.תאר())
```

```text
אין מספיק כסף
אביי: 15
```

The rule is in one place. If every part of the program uses `משוך`, no account can
go below zero. To make sure of that, write `צניעא` ("hidden") before the field, as in
`צניעא מנינא יתרה`. Then only the methods of the class can use it.
[Lesson 19](19-constructors.md) teaches this.

&lrm;`תאר` ("describe") returns text, so it has `מילתא` before its name, as in lesson 6.

## Common mistakes

Giving a field a value of the wrong type. The message names the field:

```text
לשנא דארמית
מינא חשבון(מילתא בעלים, מנינא יתרה) {
}
יהא א ליהוי חשבון("רבא", "מאה")
```

```text
קשיא בשורה 4 — סוג שדה שגוי יתרה
```

Printing a whole object. Sugya does not know what you want to see, so print a
field, or write a method like `תאר`:

```text
לשנא דארמית
מינא חשבון(מילתא בעלים, מנינא יתרה) {
}
יהא א ליהוי חשבון("רבא", 100)
תא שמע(א)
```

```text
קשיא בשורה 5 — אין להדפיס חשבון
```

Forgetting `דידי`. The message says that the variable is unknown:

```text
לשנא דארמית
מינא חשבון(מילתא בעלים, מנינא יתרה) {
    מהלך הצג() {
        תא שמע(יתרה)
    }
}
```

```text
קשיא בשורה 4 — משתנה לא מוכר יתרה
```

## Remember

- A class describes, and calling it creates an object.
- &lrm;`א.שדה` is a field, and `א.מהלך()` is a method.
- &lrm;`דידי` is the object that the method was called on.
- Put a rule about an object into its class.

A class can have up to 30 fields, and a method up to five parameters.

## Questions

**1.** What does this print?

```text
לשנא דארמית
מינא נר(מנינא אורך) {
    מהלך דלוק(שעות) {
        דידי.אורך ליהוי דידי.אורך בציר שעות זימני 2
        הדר דידי.אורך טפי 0
    }
}
יהא א ליהוי נר(10)
יהא ב ליהוי נר(6)
תא שמע(א.דלוק(3))
תא שמע(ב.דלוק(3))
תא שמע(א.אורך)
```

<details>
<summary>Solution</summary>

```text
1
0
4
```

A candle (`נר`) loses 2 for every hour. The first goes from 10 to 4, which is more
than 0. The second goes from 6 to 0, which is not.

</details>

**2.** Write a class `מלבן` (rectangle) with a width (`רוחב`) and a height
(`גובה`). Add a method that returns the area, and one that multiplies both sides by
a number. Print the area of a 3 by 4 rectangle before and after doubling its sides.
What do you expect the second area to be?

<details>
<summary>Solution</summary>

```text
לשנא דארמית
מינא מלבן(מנינא רוחב, מנינא גובה) {
    מהלך שטח() {
        הדר דידי.רוחב זימני דידי.גובה
    }

    מהלך הגדל(פי) {
        דידי.רוחב ליהוי דידי.רוחב זימני פי
        דידי.גובה ליהוי דידי.גובה זימני פי
    }
}
יהא מ ליהוי מלבן(3, 4)
תא שמע(מ.שטח())
מ.הגדל(2)
תא שמע(מ.שטח())
```

```text
12
48
```

The area is four times as large, because both sides are doubled. It is calculated
whenever you ask, and not stored in a field. A stored area could become wrong when a
side changes.

</details>

**3.** Add a method `העבר(יעד, סכום)` to `חשבון`, which moves money to another
account, but only if there is enough. A class name can be the type of a parameter:
`חשבון יעד`.

<details>
<summary>Hint</summary>

&lrm;`דידי.משוך(סכום)` already checks and withdraws.

</details>

<details>
<summary>Solution</summary>

```text
לשנא דארמית
מינא חשבון(מילתא בעלים, מנינא יתרה) {
    מהלך משוך(סכום) {
        אי סכום טפי דידי.יתרה {
            הדר לאו
        }
        דידי.יתרה בציר סכום
        הדר אין
    }

    מהלך העבר(חשבון יעד, סכום) {
        אי דידי.משוך(סכום) {
            יעד.יתרה אוסיף סכום
            הדר אין
        }
        הדר לאו
    }
}
יהא א ליהוי חשבון("רבא", 100)
יהא ב ליהוי חשבון("אביי", 20)
תא שמע(א.העבר(ב, 30))
תא שמע(א.העבר(ב, 500))
תא שמע(א.יתרה)
תא שמע(ב.יתרה)
```

```text
1
0
70
50
```

&lrm;`העבר` does not repeat the rule. It uses the method that has it.

</details>

For a finished program that uses this lesson, see
[examples/07-classes.sugya](../examples/07-classes.sugya).

---

Previous: [Text](06-text.md) | [All lessons](README.md) | Next: [Sharing objects and memory](08-sharing.md)
