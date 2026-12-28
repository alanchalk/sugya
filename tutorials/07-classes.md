# 7. Classes

A class groups values with the functions that work on them.

```text
לשנא דארמית
מינא חשבון(מילתא בעלים, מנינא יתרה) {
    מהלך הפקד(סכום) {
        דידי.יתרה ליהוי דידי.יתרה אוסיף סכום
        הדר דידי.יתרה
    }

    מהלך משוך(סכום) {
        אי סכום טפי דידי.יתרה {
            תא שמע("אין מספיק כסף")
            הדר לאו
        }
        דידי.יתרה ליהוי דידי.יתרה בציר סכום
        הדר אין
    }

    מהלך מילתא תאר() {
        הדר דידי.בעלים צרף ": " צרף דידי.יתרה
    }
}

יהא א ליהוי חשבון("רבא", 100)
יהא ב ליהוי חשבון("אביי", 20)
א.הפקד(50)
ב.משוך(70)
תא שמע(א.תאר())
תא שמע(ב.תאר())
תא שמע(ב.יתרה)
```

The file is [examples/07-classes.sugya](examples/07-classes.sugya). Run it:

```sh
./sugya run tutorials/examples/07-classes.sugya
```

It prints:

```text
אין מספיק כסף
רבא: 150
אביי: 20
20
```

## Defining a class

```text
מינא חשבון(מילתא בעלים, מנינא יתרה) {
```

`מינא` ("kind") names the class and lists its fields. Every field needs a type.
A class can have up to 30 fields.

## Creating and using objects

Call the class with one value per field, in order:

```text
יהא א ליהוי חשבון("רבא", 100)
```

A dot reaches a field (`א.יתרה`) or calls a method (`א.הפקד(50)`). Each object
has its own fields, so a deposit into `א` leaves `ב` alone.

## Methods

A function inside a class is a method. In it, `דידי` ("mine") is the object the
method was called on. Always write `דידי.יתרה`, because `יתרה` alone would be
an ordinary variable. A method takes up to five arguments besides `דידי`.

`משוך` returns `אין` or `לאו`, so you can use it in a condition:

```text
אי ב.משוך(10) {
```

## Common mistakes

Giving a field the wrong type:

```text
לשנא דארמית
מינא חשבון(מילתא בעלים, מנינא יתרה) {
}
יהא א ליהוי חשבון("רבא", "מאה")
```

```text
קשיא בשורה 4 — סוג שדה שגוי יתרה
```

Printing a whole object. Print its fields, or write a method like `תאר`:

```text
לשנא דארמית
מינא חשבון(מילתא בעלים, מנינא יתרה) {
}
יהא א ליהוי חשבון("רבא", 100)
תא שמע(א)
```

```text
קשיא בשורה 5 — אין להדפיס מופע חשבון
```

## Exercise

Write a class `מלבן` (rectangle) with a width and a height. Add a method that
returns the area and one that multiplies both sides by a number. Print the area
before and after doubling a 3 by 4 rectangle.

One solution is in [solutions/07-classes.sugya](solutions/07-classes.sugya).

---

Previous: [Text](06-text.md) | [All lessons](README.md) | Next: [Sharing objects and memory](08-sharing.md)
