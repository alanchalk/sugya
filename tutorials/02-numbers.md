# 2. Numbers and variables

Sugya calculates with whole numbers. This lesson stores them in variables.

```text
לשנא דארמית
יהא מחיר ליהוי 12
יהא כמות ליהוי 3
יהא סכום ליהוי מחיר זימני כמות
תא שמע(סכום)

סכום ליהוי סכום בציר 6
תא שמע(סכום)

תא שמע(2 אוסיף 3 זימני 4)
תא שמע((2 אוסיף 3) זימני 4)
תא שמע(17 פליג 5)
תא שמע(17 שיורא 5)
תא שמע(בציר 7)
```

The file is [examples/02-numbers.sugya](examples/02-numbers.sugya). Run it:

```sh
./sugya run tutorials/examples/02-numbers.sugya
```

It prints:

```text
36
30
14
20
3
2
-7
```

## Variables

`יהא` ("let there be") declares a variable, and `ליהוי` gives it a value:

```text
יהא מחיר ליהוי 12
```

To change it later, leave out `יהא`:

```text
סכום ליהוי סכום בציר 6
```

## Arithmetic

| Word | Meaning | Example | Result |
|---|---|---|---|
| `אוסיף` | add | `2 אוסיף 3` | 5 |
| `בציר` | subtract, or negate | `5 בציר 2` | 3 |
| `זימני` | multiply | `4 זימני 3` | 12 |
| `פליג` | divide | `17 פליג 5` | 3 |
| `שיורא` | remainder | `17 שיורא 5` | 2 |

Multiplication and division happen before addition and subtraction. Use
parentheses to change the order. Division drops the fraction, and dividing by
zero stops the program with an error.

You can also write zero to ten as words:
`אפס חד תרין תלת ארבע חמש שית שבע תמני תשע עשר`. These words, like the
operators, cannot be variable names.

## Common mistakes

Using a variable that was never declared:

```text
לשנא דארמית
תא שמע(סכום)
```

```text
קשיא בשורה 2 — משתנה לא מוכר סכום
```

Using symbols instead of words:

```text
לשנא דארמית
תא שמע(2 + 3)
```

```text
קשיא בשורה 2 — בלשון ארמית יש להשתמש במילים
```

## Exercise

Store 135 minutes in a variable. Print the number of full hours, then the
minutes left over.

One solution is in [solutions/02-numbers.sugya](solutions/02-numbers.sugya).

---

Previous: [Hello, world](01-hello.md) | [All lessons](README.md) | Next: [Input and conditions](03-conditions.md)
