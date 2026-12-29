# 11. Project: a small shop

**You will learn to** plan a larger program, and build it in small steps that you
can check one by one.

You need: everything so far. This lesson has almost no new words. What is new is how
to put them together.

## The plan

The program should show the products of a shop, ask what the customer wants and how
many, and keep track of the stock and the money. Where do you begin?

Look for the **things** in this description. They often become classes:

- A product (`מוצר`) has a name, a price (`מחיר`) and a stock (`מלאי`).
- A cash register (`קופה`) has a sum and a number of sales (`עסקאות`).

Then look for the **actions**: show the menu, and sell. They become functions or
methods.

Do not write it all at once. If fifty new lines do not work, the mistake can be
anywhere. After five new lines, you know where to look.

## Step 1: a product

Start with the smallest part, and add a line that tests it:

```text
לשנא דארמית
מינא מוצר(מילתא שם, מנינא מחיר, מנינא מלאי) {
    מהלך מילתא תאר() {
        הדר דידי.שם צרף " - " צרף דידי.מחיר צרף " זוז, במלאי " צרף דידי.מלאי
    }
}

תא שמע(מוצר("יין", 4, 10).תאר())
```

```text
יין - 4 זוז, במלאי 10
```

This works, so remove the test line and keep the class.

## Step 2: the menu

Below the class, add a function that shows a list of products, and test it as well:

```text
לשנא דארמית
מינא מוצר(מילתא שם, מנינא מחיר, מנינא מלאי) {
    מהלך מילתא תאר() {
        הדר דידי.שם צרף " - " צרף דידי.מחיר צרף " זוז, במלאי " צרף דידי.מלאי
    }
}

מהלך הצג(סדרא מוצר מוצרים) {
    יהא נ ליהוי 0
    כל כמה ד נ זוטר מוצרים.מנין() {
        תא שמע((נ אוסיף 1) צרף ". " צרף מוצרים[נ].תאר())
        נ אוסיף 1
    }
    תא שמע("0. יציאה")
}

יהא מוצרים ליהוי סדרא מוצר()
מוצרים.הוסף(מוצר("יין", 4, 10))
מוצרים.הוסף(מוצר("פת", 1, 5))
מוצרים.הוסף(מוצר("שמן", 7, 3))
הצג(מוצרים)
```

```text
1. יין - 4 זוז, במלאי 10
2. פת - 1 זוז, במלאי 5
3. שמן - 7 זוז, במלאי 3
0. יציאה
```

People count from 1, but positions start at 0. That is why the menu shows
`נ אוסיף 1`. Remember this difference, because you will need it in the other
direction in step 4.

## Step 3: a sale

What can go wrong in a sale? The amount can be too large, zero or negative. Check
that first. Only then change anything. Put this below `הצג`:

```text
מינא קופה(מנינא סכום, מנינא עסקאות) {
    מהלך מכור(מוצר פריט, כמות) {
        אי כמות זוטר 1 או כמות טפי פריט.מלאי {
            הדר לאו
        }
        פריט.מלאי בציר כמות
        דידי.סכום אוסיף פריט.מחיר זימני כמות
        דידי.עסקאות אוסיף 1
        הדר אין
    }
}
```

Replace the last line, `הצג(מוצרים)`, with a test. Try a good sale and a bad one:

```text
יהא ק ליהוי קופה(0, 0)
תא שמע(ק.מכור(מוצרים[0], 3))
תא שמע(ק.מכור(מוצרים[1], 9))
תא שמע(ק.סכום)
הצג(מוצרים)
```

You should see:

```text
1
0
12
1. יין - 4 זוז, במלאי 7
2. פת - 1 זוז, במלאי 5
3. שמן - 7 זוז, במלאי 3
0. יציאה
```

The stock of the wine fell to 7 in the list too. `מכור` received a reference to the
product, not a copy, as you learned in lesson 8.

&lrm;`מכור` prints nothing. It returns whether it succeeded, and leaves it to the main
program to tell the customer.

## Step 4: the main loop

All the parts work, so now connect them. Remove the test lines, except for the one
that creates `ק`, and add:

```text
יהא בחירה ליהוי 0

כל כמה ד אין {
    הצג(מוצרים)
    בחירה ליהוי בעי()
    אי בחירה שוי 0 {
        פוק
    }
    אי בחירה זוטר 0 או בחירה טפי מוצרים.מנין() {
        תא שמע("אין מוצר כזה")
        זיל
    }
    תא שמע("כמה?")
    אי ק.מכור(מוצרים[בחירה בציר 1], בעי()) {
        תא שמע("נמכר. בקופה: " צרף ק.סכום)
    } ואי לאו {
        תא שמע("אי אפשר למכור כמות כזאת")
    }
}

תא שמע("עסקאות: " צרף ק.עסקאות)
תא שמע("בקופה: " צרף ק.סכום)
```

&lrm;`בחירה` is the customer's choice. Each round does one thing after another:

1. Show the menu, and read a choice.
2. If it is 0, leave with `פוק`.
3. If there is no such product, go back to the menu with `זיל`. After this line, the
   choice is certainly valid.
4. Read the amount and sell. `בחירה בציר 1` turns the customer's number back into a
   position.

Run it. Buy 3 of product 1, then 9 of product 2, choose product 8, and leave with 0.
Try to break it: what happens with an amount of -5?

Compare your program with [examples/11-project.sugya](../examples/11-project.sugya)
if something does not work.

## Remember

- Things become classes, and actions become functions.
- Add a little, test it, and only then go on.
- Check everything first, and change things after that.
- Let the parts return results, and let the main program talk to the user.

## Questions

These change your finished program. They get harder.

**1.** Why does the program ask for the product before the amount, and not read both
and check them at the end?

<details>
<summary>Solution</summary>

The customer hears about a wrong product immediately, and does not type an amount
for nothing. It also protects the program: `מוצרים[בחירה בציר 1]` stops with an error
if the position does not exist.

</details>

**2.** Give a discount: whoever buys five or more pays 1 זוז less for each item. Bread
costs only 1, and nothing should be free, so the price never goes below 1.

<details>
<summary>Hint</summary>

Give `מוצר` a method that returns the price of one item for a given amount.

</details>

<details>
<summary>Solution</summary>

Add this method to `מוצר`:

```text
    מהלך מחירל(כמות) {
        אי כמות טפי או שוי 5 ובהדי דידי.מחיר טפי 1 {
            הדר דידי.מחיר בציר 1
        }
        הדר דידי.מחיר
    }
```

In `מכור`, change the line that adds to the sum:

```text
        דידי.סכום אוסיף פריט.מחירל(כמות) זימני כמות
```

Five wines now cost 15 instead of 20. The price is a matter for the product, so the
register does not need to know about discounts.

</details>

**3.** Add an option to the menu, numbered -1, that adds stock to a product.

<details>
<summary>Solution</summary>

In `הצג`, add a line at the end:

```text
    תא שמע("-1. חידוש מלאי")
```

In the main loop, add this directly after the block with `פוק`. It must be there,
because the next check rejects every negative number:

```text
    אי בחירה שוי בציר 1 {
        תא שמע("איזה מוצר?")
        בחירה ליהוי בעי()
        אי בחירה טפי 0 ובהדי בחירה זוטר או שוי מוצרים.מנין() {
            תא שמע("כמה להוסיף?")
            מוצרים[בחירה בציר 1].מלאי ליהוי מוצרים[בחירה בציר 1].מלאי אוסיף בעי()
        }
        זיל
    }
```

After square brackets the short form of `אוסיף` does not work, so this line is written in
full.

A negative amount would lower the stock. How would you prevent that?

</details>

---

Previous: [Lists](10-lists.md) | [All lessons](README.md) | Next: [Windows](12-windows.md)
