# 11. Under the hood

Sugya is a compiler: it turns your program into instructions for the processor.
This lesson is optional and shows the result.

```text
לשנא דארמית
יהא נ ליהוי 3
כל כמה ד נ טפי 0 {
    תא שמע(נ)
    נ ליהוי נ בציר 1
}
```

## See the assembly

```sh
./sugya asm tutorials/examples/11-machine.sugya
```

The output depends on your Mac. On Apple silicon the loop looks like this:

```asm
Lloop1:
  ldr x0, [x29, #-8]
  str x0, [sp, #-16]!
  mov x0, #0
  mov x1, x0
  ldr x0, [sp], #16
  cmp x0, x1
  cset x0, gt
  cbz x0, Lend1
  // line 4
  ldr x0, [x29, #-8]
  bl _sugya_print_number
  // line 5
  ldr x0, [x29, #-8]
  str x0, [sp, #-16]!
  mov x0, #1
  mov x1, x0
  ldr x0, [sp], #16
  sub x0, x0, x1
  str x0, [x29, #-8]
  // line 6
  b Lloop1
Lend1:
```

On an Intel Mac:

```asm
Lloop1:
  mov rax, [rbp - 8]
  push rax
  mov rax, 0
  mov rcx, rax
  pop rax
  cmp rax, rcx
  setg al
  movzx eax, al
  test rax, rax
  jz Lend1
  # line 4
  mov rax, [rbp - 8]
  mov rsi, rax
  lea rdi, [rip + Lfmt]
  xor eax, eax
  call _printf
  # line 5
  mov rax, [rbp - 8]
  push rax
  mov rax, 1
  mov rcx, rax
  pop rax
  sub rax, rcx
  mov [rbp - 8], rax
  # line 6
  jmp Lloop1
Lend1:
```

Comments like `line 4` point to lines in your source. In both versions:

- `נ` lives in memory just below the frame pointer (`x29` or `rbp`).
- Each expression leaves its result in one register (`x0` or `rax`).
- The left side of an operation is saved on the stack while the right side is
  calculated.
- The loop is a label at the top, a jump out when the condition is false and a
  jump back at the end.

## Let it optimize

Add `-O` to remove unnecessary steps. The same loop on Apple silicon:

```asm
Lloop1:
  ldr x0, [x29, #-8]
  mov x1, #0
  cmp x0, x1
  b.le Lend1
  // line 4
  ldr x0, [x29, #-8]
  bl _sugya_print_number
  // line 5
  ldr x0, [x29, #-8]
  mov x1, #1
  sub x0, x0, x1
  str x0, [x29, #-8]
  // line 6
  b Lloop1
Lend1:
```

The saves to the stack are gone, and the comparison jumps directly.

## Build a program to keep

```sh
./sugya build tutorials/examples/11-machine.sugya -O
./tutorials/examples/11-machine
```

`build` refuses to overwrite an existing file, so delete the old one first. To
compile for the other kind of Mac, set `SUGYA_ARCH` to `arm64` or `x86_64`:

```sh
SUGYA_ARCH=arm64 ./sugya asm tutorials/examples/11-machine.sugya
```

## Where to go next

- The [README](../README.md) is the short language reference.
- [DEVELOPMENT.md](../DEVELOPMENT.md) explains how the compiler works and how to
  add a feature to it.

---

Previous: [Project: a small shop](10-project.md) | [All lessons](README.md)
