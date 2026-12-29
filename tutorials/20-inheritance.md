# 20. Inheritance

**You will learn to** build a class from another one, and let each kind of object do
the same thing in its own way.

You need: constructors from [lesson 19](19-constructors.md) and lists from
[lesson 10](10-lists.md).

## Step 1: אב ותולדה

The Mishnah in Bava Kamma begins with fathers (`אבות`), and the Gemara asks about their
offspring (`תולדות`). A `תולדה` has what its `אב` has, and something of its own. Classes
work in the same way:

```text
לשנא דארמית
מינא חיה(מילתא שם) {
    מהלך הצג() {
        תא שמע("שמי " צרף דידי.שם)
    }
}

מינא כלב(מנינא גיל) תולדת חיה {
    מהלך הזדקן() {
        דידי.גיל אוסיף 1
        הדר דידי.גיל
    }
}

יהא כ ליהוי כלב("רקסי", 3)
כ.הצג()
תא שמע(כ.הזדקן())
```

```text
שמי רקסי
4
```

`תולדת חיה` makes a dog (`כלב`) a kind of animal (`חיה`). This is called **inheritance**.
`חיה` is the **parent**, and `כלב` is a **subclass**. The dog has the field `שם` and the
method `הצג`, although its own class mentions neither.

Pass the parent's fields first, and then the new ones: a name, then an age.

## Step 2: do it differently

A subclass can replace a method of its parent. Every animal has a sound (`קול`), but not
the same one:

```text
לשנא דארמית
מינא חיה(מילתא שם) {
    מהלך מילתא קול() {
        הדר "..."
    }

    מהלך הצג() {
        תא שמע(דידי.שם צרף ": " צרף דידי.קול())
    }
}

מינא כלב() תולדת חיה {
    מהלך מילתא קול() {
        הדר "הב"
    }
}

יהא ד ליהוי חיה("דג")
יהא כ ליהוי כלב("רקסי")
ד.הצג()
כ.הצג()
```

```text
דג: ...
רקסי: הב
```

Look at the last line again. `הצג` is written in `חיה`, and knows nothing about dogs.
Yet `דידי.קול()` found the sound of the dog. The method is chosen by **the object**, not by
the class where the call is written.

## Step 3: one list, many kinds

A dog is an animal, so it can go wherever an animal is needed:

```text
לשנא דארמית
מינא חיה(מילתא שם) {
    מהלך מילתא קול() {
        הדר "..."
    }
}
מינא כלב() תולדת חיה {
    מהלך מילתא קול() {
        הדר "הב"
    }
}
מינא חתול() תולדת חיה {
    מהלך מילתא קול() {
        הדר "מיאו"
    }
}

מהלך השמע(חיה ח) {
    תא שמע(ח.שם צרף ": " צרף ח.קול())
}

יהא חיות ליהוי [כלב("רקסי"), חתול("מיצי")]
חיות.הוסף(חיה("דג"))
יהא נ ליהוי 0
כל כמה ד נ זוטר חיות.מנין() {
    השמע(חיות[נ])
    נ אוסיף 1
}
```

```text
רקסי: הב
מיצי: מיאו
דג: ...
```

`השמע` has no question such as "is this a dog?". If you add a cow tomorrow, neither
`השמע` nor the loop changes. This is the main reason to use inheritance.

The opposite does not work: not every animal is a dog, so an animal cannot go where a
`כלב` is required.

## Step 4: ask the parent

Sometimes you want to add to the parent's method, and not to replace all of it. `אב`
("father") calls the parent's version on the same object:

```text
לשנא דארמית
מינא חיה(מילתא שם) {
    מהלך הצג() {
        תא שמע("שמי " צרף דידי.שם)
    }
}
מינא חתול() תולדת חיה {
    מהלך הצג() {
        אב.הצג()
        תא שמע("ועכשיו אני ישן")
    }
}

יהא ח ליהוי חתול("מיצי")
ח.הצג()
```

```text
שמי מיצי
ועכשיו אני ישן
```

What would `דידי.הצג()` do there? It would call the cat's own `הצג`, which would call
itself again, without end.

## Step 5: constructors

A subclass can have its own `בנה`. It normally begins by letting the parent build its
part:

```text
לשנא דארמית
מינא חיה(מילתא שם) {
    בנה(מילתא שם) {
        דידי.שם ליהוי שם
    }
}
מינא חתול(מנינא נשמות) תולדת חיה {
    בנה(מילתא שם) {
        אב.בנה("החתול " צרף שם)
        דידי.נשמות ליהוי 9
    }
}

יהא ח ליהוי חתול("מיצי")
תא שמע(ח.שם צרף ", נשמות: " צרף ח.נשמות)
```

```text
החתול מיצי, נשמות: 9
```

When the parent has a `בנה` and the subclass adds fields, the subclass must have a `בנה`
too. Otherwise nobody would set the new fields. A subclass without new fields simply
uses the `בנה` of its parent.

## When not to use it

Say the sentence "a ... is a ...". A dog is an animal, so inheritance fits. A house is
not a door, but it **has** a door, so the door should be a field, as in
[lesson 9](09-nested.md).

## Common mistakes

Replacing a method with different parameters or another return type. Code that knows
only the parent could not call it:

```text
לשנא דארמית
מינא חיה(מילתא שם) {
    מהלך מילתא קול() {
        הדר "..."
    }
}
מינא כלב() תולדת חיה {
    מהלך קול() {
        הדר 5
    }
}
```

```text
קשיא בשורה 8 — החתימה של כלב.קול שונה מזו של חיה.קול
```

Using a private field of the parent. `צניעא` hides it from subclasses too, so the parent
needs a method for it:

```text
לשנא דארמית
מינא חיה(צניעא מנינא גיל) {
}
מינא כלב() תולדת חיה {
    מהלך זקן() {
        הדר דידי.גיל טפי 10
    }
}
```

```text
קשיא בשורה 6 — גיל צניעא במינא חיה
```

Putting an animal into a list of dogs. The first element decides the type of the list:

```text
לשנא דארמית
מינא חיה(מילתא שם) {
}
מינא כלב() תולדת חיה {
}
יהא כלבים ליהוי [כלב("רקסי")]
כלבים.הוסף(חיה("דג"))
```

```text
קשיא בשורה 7 — סוג איבר שגוי, נדרש כלב
```

## Remember

- `מינא כלב(...) תולדת חיה` has all the fields and methods of `חיה`.
- The object decides which version of a method runs.
- `אב.` calls the version of the parent.
- A subclass can be used wherever its parent is required, but not the opposite.

A class has one parent, which must be written before it.

## Questions

**1.** What does this print?

```text
לשנא דארמית
מינא א_() {
    מהלך ערך() {
        הדר 1
    }
    מהלך כפול() {
        הדר דידי.ערך() זימני 2
    }
}
מינא ב_() תולדת א_ {
    מהלך ערך() {
        הדר אב.ערך() אוסיף 10
    }
}
מינא ג_() תולדת ב_ {
}
תא שמע(א_().כפול())
תא שמע(ג_().כפול())
```

<details>
<summary>Solution</summary>

```text
2
22
```

`ג_` has no `ערך` of its own, so it uses the nearest one, in `ב_`. That returns 1 + 10.
`כפול` comes from `א_`, but calls the `ערך` of the object.

</details>

**2.** Write a class `עובד` (worker) with a name, an hourly wage (`שכר`) and hours
(`שעות`), and a method `לתשלום()` that returns what to pay. A manager (`מנהל`) also gets a
fixed bonus (`תוספת`). Print the total for a worker and a manager.

<details>
<summary>Hint</summary>

The manager's method needs the parent's result. Do not write the calculation twice.

</details>

<details>
<summary>Solution</summary>

```text
לשנא דארמית
מינא עובד(מילתא שם, מנינא שכר, מנינא שעות) {
    מהלך לתשלום() {
        הדר דידי.שכר זימני דידי.שעות
    }
}
מינא מנהל(מנינא תוספת) תולדת עובד {
    מהלך לתשלום() {
        הדר אב.לתשלום() אוסיף דידי.תוספת
    }
}
יהא עובדים ליהוי [עובד("רבא", 40, 10), מנהל("אביי", 50, 10, 200)]
יהא סכום ליהוי 0
יהא נ ליהוי 0
כל כמה ד נ זוטר עובדים.מנין() {
    סכום אוסיף עובדים[נ].לתשלום()
    נ אוסיף 1
}
תא שמע(סכום)
```

```text
1100
```

The worker gets 400, and the manager 500 + 200.

</details>

**3.** For each pair, should the second be a `תולדת` of the first, or a field of it?
Vehicle and bus. Bus and driver. Book and page. Book and dictionary.

<details>
<summary>Solution</summary>

A bus is a vehicle, and a dictionary is a book: these are subclasses. A bus has a
driver, and a book has pages: these are fields.

</details>

For a finished program that uses this lesson, see
[examples/20-inheritance.sugya](../examples/20-inheritance.sugya).

---

Previous: [Constructors and private members](19-constructors.md) | [All lessons](README.md) | Next: [Interfaces](21-interfaces.md)
