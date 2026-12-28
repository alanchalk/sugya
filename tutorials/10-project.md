# 10. Project: a small shop

This program combines everything so far: a shop with a menu, stock and a cash
register.

```text
לשנא דארמית
מינא מוצר(מילתא שם, מנינא מחיר, מנינא מלאי) {
    מהלך מילתא תאר() {
        הדר דידי.שם צרף " - " צרף דידי.מחיר צרף " זוז, במלאי " צרף דידי.מלאי
    }
}

מינא קופה(מנינא סכום, מנינא עסקאות) {
}

מינא חנות(מוצר ראשון, מוצר שני, קופה קופתנו) {
    מהלך הצג() {
        תא שמע("1. " צרף דידי.ראשון.תאר())
        תא שמע("2. " צרף דידי.שני.תאר())
        תא שמע("0. יציאה")
    }

    מהלך מוצר בחר(מספר) {
        אי מספר שוי 1 {
            הדר דידי.ראשון
        }
        הדר דידי.שני
    }

    מהלך מכור(מוצר פריט, כמות) {
        אי כמות זוטר 1 או כמות טפי פריט.מלאי {
            תא שמע("אי אפשר למכור כמות כזאת")
            הדר לאו
        }
        יהא לתשלום ליהוי פריט.מחיר זימני כמות
        פריט.מלאי ליהוי פריט.מלאי בציר כמות
        דידי.קופתנו.סכום ליהוי דידי.קופתנו.סכום אוסיף לתשלום
        דידי.קופתנו.עסקאות ליהוי דידי.קופתנו.עסקאות אוסיף 1
        תא שמע("לתשלום: " צרף לתשלום)
        הדר אין
    }
}

יהא ח ליהוי חנות(מוצר("יין", 4, 10), מוצר("פת", 1, 5), קופה(0, 0))
יהא בחירה ליהוי 0

כל כמה ד אין {
    ח.הצג()
    בחירה ליהוי בעי()
    אי בחירה שוי 0 {
        פוק
    }
    אי בחירה זוטר 0 או בחירה טפי 2 {
        תא שמע("אין מוצר כזה")
        זיל
    }
    תא שמע("כמה?")
    ח.מכור(ח.בחר(בחירה), בעי())
}

תא שמע("עסקאות: " צרף ח.קופתנו.עסקאות)
תא שמע("בקופה: " צרף ח.קופתנו.סכום)
```

The file is [examples/10-project.sugya](examples/10-project.sugya). Run it:

```sh
./sugya run tutorials/examples/10-project.sugya
```

With the input `1`, `3`, `2`, `9`, `0`, it prints:

```text
1. יין - 4 זוז, במלאי 10
2. פת - 1 זוז, במלאי 5
0. יציאה
כמה?
לתשלום: 12
1. יין - 4 זוז, במלאי 7
2. פת - 1 זוז, במלאי 5
0. יציאה
כמה?
אי אפשר למכור כמות כזאת
1. יין - 4 זוז, במלאי 7
2. פת - 1 זוז, במלאי 5
0. יציאה
עסקאות: 1
בקופה: 12
```

## Reading the program

Start from the bottom, where the main loop shows the flow:

1. Show the menu and read a choice.
2. `פוק` on 0, or `זיל` back to the menu if the product does not exist.
3. Read an amount and sell.

Then look at how the work is divided:

- **`מוצר`** knows how to describe itself.
- **`חנות`** holds two products and a register, and applies the rules of a sale.
- **`בחר`** returns the product itself, not a copy. When `מכור` lowers its stock,
  the shop's own product changes, and the next menu shows it.

`לתשלום` is declared after the `אי` block but not inside it, which is allowed.

## Make it yours

There is no single right answer to these. They get harder:

1. Give a discount of 1 זוז per item when buying five or more.
2. Add a menu option that restocks a product.
3. Add a third product. How many places did you have to change?

The last one hurts because Sugya has no lists yet.

---

Previous: [Objects inside objects](09-nested.md) | [All lessons](README.md) | Next: [Under the hood](11-machine.md)
