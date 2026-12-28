# 8. Sharing objects and memory

Assigning an object does not copy it. This lesson shows what happens instead.

```text
לשנא דארמית
מינא מונה(מנינא ערך) {
    מהלך קדם() {
        דידי.ערך ליהוי דידי.ערך אוסיף 1
        הדר דידי.ערך
    }
}

יהא א ליהוי מונה(1)
יהא ב ליהוי א
ב.קדם()
תא שמע(א.ערך)

ב ליהוי מונה(100)
ב.קדם()
תא שמע(א.ערך)
תא שמע(ב.ערך)
```

The file is [examples/08-sharing.sugya](examples/08-sharing.sugya). Run it:

```sh
./sugya run tutorials/examples/08-sharing.sugya
```

It prints:

```text
2
2
101
```

## Two names, one object

After `יהא ב ליהוי א`, both names refer to the same counter:

```text
א ──┐
    ├──▶ ערך = 1
ב ──┘
```

`ב.קדם()` changes that counter, so `א.ערך` prints 2. Then `ב` receives a new
object, and from there the two are independent.

Numbers behave differently: assigning a number copies it. Text is also shared,
but it can never change, so you will not notice.

## Who cleans up?

Each object counts how many references it has. When the count reaches 0, its
memory is freed. You never do this yourself, but you can watch it happen:

```sh
SUGYA_TRACE=1 ./sugya run tutorials/examples/08-sharing.sugya
```

The trace appears together with the program's output. Addresses differ between
runs, but the steps look like this (`A` and `B` stand for addresses):

```text
new A refs=1
retain A refs=2
new B refs=1
release A refs=1
release A refs=0
release B refs=0
```

Compare the lines with the program. Every `new` should end in a `release` with
`refs=0`.

## Exercise

Add a method to `מונה` that returns an independent copy. Show that changing the
copy leaves the original alone.

One solution is in [solutions/08-sharing.sugya](solutions/08-sharing.sugya).

---

Previous: [Classes](07-classes.md) | [All lessons](README.md) | Next: [Objects inside objects](09-nested.md)
