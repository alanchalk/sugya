# 9. Objects inside objects

A field can hold another object, and functions can take and return objects.

```text
לשנא דארמית
מינא כתובת(מילתא עיר, מנינא מספר) {
}

מינא אדם(מילתא שמא, כתובת בית) {
    מהלך מילתא תאר() {
        הדר דידי.שמא צרף " גר ב" צרף דידי.בית.עיר
    }
}

מהלך אדם שכן(אדם א, מילתא שם) {
    הדר אדם(שם, א.בית)
}

מהלך עבור(אדם א, מילתא עיר, מספר) {
    א.בית ליהוי כתובת(עיר, מספר)
}

יהא א ליהוי אדם("אביי", כתובת("פומבדיתא", 3))
יהא ב ליהוי שכן(א, "רבא")
תא שמע(ב.תאר())

א.בית.עיר ליהוי "נהרדעא"
תא שמע(ב.תאר())

עבור(ב, "מחוזא", 7)
תא שמע(א.תאר())
תא שמע(ב.תאר())
תא שמע(שכן(ב, "רמי").בית.מספר)
```

The file is [examples/09-nested.sugya](examples/09-nested.sugya). Run it:

```sh
./sugya run tutorials/examples/09-nested.sugya
```

It prints:

```text
רבא גר בפומבדיתא
רבא גר בנהרדעא
אביי גר בנהרדעא
רבא גר במחוזא
7
```

## Class types

A class name works as a type, just like `מילתא` and `מנינא`:

```text
מינא אדם(מילתא שמא, כתובת בית) {
מהלך אדם שכן(אדם א, מילתא שם) {
```

The first is a person whose `בית` is a `כתובת`. The second is a function that
takes a person and some text, and returns a person.

You can chain dots: `א.בית.עיר`, or even `שכן(ב, "רמי").בית.מספר`.

## Sharing, again

Follow the output of the program:

1. `שכן` gives the new person the same address object, not a copy.
2. Changing `א.בית.עיר` therefore moves both people to `נהרדעא`.
3. `עבור` gives `ב` a new address object, so `א` stays where it was.

To change something for everyone who shares it, change a field inside it. To
change it for one owner, assign a new object.

## Order matters

A field can only use a class defined above it:

```text
לשנא דארמית
מינא אדם(כתובת בית) {
}
מינא כתובת(מילתא עיר) {
}
```

```text
קשיא בשורה 2 — סוג שדה חייב להיות מוגדר קודם: כתובת
```

The message says the type must be defined earlier. For the same reason, a class
cannot contain itself. Function parameters and return types have no such limit.

## Exercise

Write the classes `מחבר` (author) and `ספר` (book), where a book has a title and
an author. Add a function that takes a book and a title, and returns a sequel by
the same author. Print both books.

One solution is in [solutions/09-nested.sugya](solutions/09-nested.sugya).

---

Previous: [Sharing objects and memory](08-sharing.md) | [All lessons](README.md) | Next: [Project: a small shop](10-project.md)
