# 17. Under the hood

**You will learn** what Sugya does with your program before it runs. This lesson is
optional. You do not need it to write programs, but it removes some of the mystery.

You need: variables and loops from [lesson 4](04-loops.md).

## Step 1: what a processor understands

A processor does not know `יהא` or `תא שמע`. It knows a few hundred very small
instructions, such as "add these two numbers". It has two places for values:

- **Registers** are a few places inside the processor. They are very fast, and
  calculations happen there. They have names such as `rax` or `x0`.
- **Memory** is large but slower. Your variables are there.

A **compiler** translates your program into such instructions. Sugya is a compiler.
When you write `./sugya run`, it translates first, and then the processor runs the
result.

## Step 2: see one line translated

Put this in `practice.sugya`:

```text
לשנא דארמית
תא שמע(2 אוסיף 3)
```

`asm` prints the translation instead of running it. This readable form of instructions
is called **assembly**:

```sh
./sugya asm practice.sugya
```

The result depends on your processor. On an Intel Mac, line 2 becomes this. The
explanations on the right are added here:

```asm
  # line 2
  mov rax, 2              # put 2 in the register rax
  push rax                # save it on the stack
  mov rax, 3              # put 3 in rax
  mov rcx, rax            # copy it to rcx
  pop rax                 # bring the 2 back to rax
  add rax, rcx            # rax = rax + rcx
  mov rsi, rax            # pass the result...
  lea rdi, [rip + Lfmt]
  xor eax, eax
  call _printf            # ...to a function that prints
```

Each instruction does almost nothing, but together they do what you asked. The
**stack** is a part of memory for saving values for a moment, like a pile of plates:
`push` puts one on top, and `pop` takes the top one off.

Why save the 2 at all? Here it looks unnecessary. But the right side could be a long
calculation that needs `rax` itself. Sugya always does it the safe way, so the same
translation works for every expression.

## Step 3: a loop is a jump

Processors have no loops. Now translate this program:

```text
לשנא דארמית
יהא נ ליהוי 3
כל כמה ד נ טפי 0 {
    תא שמע(נ)
    נ ליהוי נ בציר 1
}
```

Without the details in the middle, the loop on an Intel Mac is:

```asm
Lloop1:
  mov rax, [rbp - 8]      # rax = נ
  ...                     # compare it with 0; rax = 1 or 0
  test rax, rax
  jz Lend1                # if it is 0, jump to Lend1
  ...                     # print נ
  ...                     # subtract 1 from נ
  jmp Lloop1              # jump back to Lloop1
Lend1:
```

`Lloop1` and `Lend1` are **labels**, which are names for places in the program. The
whole loop is one jump out when the condition is false, and one jump back at the end.

You can now see what your words really are:

| In Sugya | For the processor |
|---|---|
| the variable `נ` | the place `[rbp - 8]` in memory |
| `כל כמה ד` | a check with a jump out, and a jump back |
| `פוק` | a jump to `Lend1` |
| `זיל` | a jump to `Lloop1` |

On Apple silicon the names are different, but the idea is the same. `נ` is at
`[x29, #-8]`, `x0` has the role of `rax`, `cbz` jumps out, and `b` jumps back.

Run `asm` on this program and find these parts. Comments such as `line 4` tell you
which line of your program each part belongs to.

## Step 4: let it optimize

You noticed that the translation does unnecessary work. With `-O`, Sugya looks for such
places and shortens them:

```sh
./sugya asm practice.sugya -O
```

On an Intel Mac, the whole beginning of the loop is now:

```asm
Lloop1:
  cmp qword ptr [rbp - 8], 0
  jle Lend1
```

Compare `נ` with 0, and jump out if it is less or equal. Before, this took ten
instructions. The condition also turned around. You wrote "continue if greater", and
the processor is told "leave if less or equal".

The program does exactly the same as before, only with less work.

## Step 5: a program to keep

`run` translates your program every time and then throws the result away. `build` keeps
it:

```sh
./sugya build practice.sugya -O
./practice
```

`practice` is now a program like any other on your computer, and it runs without
Sugya. If the file already exists, `build` does not replace it unless you add
`--force`.

It contains instructions for one kind of processor. To see the instructions for
the other kind of Mac, name it:

```sh
./sugya asm practice.sugya --arch arm64
./sugya asm practice.sugya --arch x86_64
```

## Remember

- A compiler translates a program into instructions for the processor.
- Calculations happen in registers, and variables are in memory.
- Loops and conditions become jumps.
- `asm` shows the translation, `-O` shortens it, and `build` keeps it.

## Questions

**1.** An `אי` without `ואי לאו` also becomes jumps. How many does it need, and where do
they go? Check with `asm`.

<details>
<summary>Solution</summary>

One: if the condition is false, jump to the end of the block. There is no jump back,
and that is the only difference between `אי` and a loop. With `ואי לאו` there is a
second jump, at the end of the first block, which skips the other one.

</details>

**2.** In step 2, `rax` receives 2, then 3, and then 2 again. What would the result be
without `push` and `pop`?

<details>
<summary>Solution</summary>

6. The 3 would replace the 2 in `rax`, and `rcx` is a copy of it, so the processor
would add 3 and 3. The stack protects the left side while the right side is calculated.

</details>

**3.** Compare the assembly of these two programs, with and without `-O`. Is the short
form faster?

```text
לשנא דארמית
יהא נ ליהוי 3
נ ליהוי נ אוסיף 1
```

```text
לשנא דארמית
יהא נ ליהוי 3
נ אוסיף 1
```

<details>
<summary>Solution</summary>

No. Both give the same instructions. The short form saves work for you, not for the
processor, so choose the one that is easier to read.

</details>

## Where to go next

[DEVELOPMENT.md](../DEVELOPMENT.md) explains how the compiler itself works, and how to
add a feature to it. The program from step 3 is in
[examples/17-machine.sugya](../examples/17-machine.sugya).

---

Previous: [Project: a to-do list](16-todo.md) | [All lessons](README.md) | Next: [Mathematics](18-math.md)
