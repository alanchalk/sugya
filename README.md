# Sugya

Sugya is a small Talmudic-Aramaic-inspired programming language that compiles
to native x86-64 or ARM64 code. Its source is UTF-8, and its vocabulary uses
Hebrew and Aramaic words.

This repository contains:

- the Sugya compiler (`sugya.cpp`)
- the C runtime (`runtime.c`)
- the `sugya` command-line launcher
- examples and tutorials
- a VS Code extension
- a regression test suite

If you are learning Sugya, begin with the
[tutorials](tutorials/README.md). If you want to use the language now, follow
the setup and command examples below.

## 1. Requirements

You need:

- macOS, Linux, or Windows
- an x86-64 or ARM64 host
- a C++17 compiler
- the system C compiler (`cc`)
- a shell

On macOS, install Apple Command Line Tools if `c++` or `cc` is not available:

```sh
xcode-select --install
```

The Unix launcher compiles `sugya.cpp` on first use and stores the compiler in
a local `.sugyac-*` cache.

### Native Windows requirements

Windows support uses the native x64 Microsoft toolchain. It does not use WSL,
Cygwin, or a Unix shell.

Install Visual Studio Build Tools with the **Desktop development with C++**
workload. Open an **x64 Native Tools Command Prompt for Visual Studio**, where
`cl.exe` and `ml64.exe` are available.

The Windows launcher:

- compiles `sugya.cpp` with `cl`
- emits MASM x64 assembly
- assembles it with `ml64`
- compiles `runtime.c` with `cl`
- links the native executable with the MSVC linker

It compiles the compiler and runtime in a temporary directory for each
invocation.

Windows support currently targets x86-64. ARM64 Windows is not yet supported.

## 2. Set up the project

Open Terminal in this repository and make the launcher executable:

```sh
chmod +x sugya
```

Check that it can run:

```sh
./sugya run examples/hello.sugya
```

The expected output is:

```text
שלום עולם!
120
```

The launcher finds `sugya.cpp` and `runtime.c` beside itself, so keep those
three files together.

## 3. Run a Sugya program

The basic command is:

```sh
./sugya run path/to/file.sugya
```

For example:

```sh
./sugya run examples/concat.sugya
```

`run`:

1. compiles the source to assembly
2. links the assembly with `runtime.c`
3. executes the resulting native program

The generated executable is temporary. It is removed when the command ends.

### Run on Windows

From an x64 Native Tools Command Prompt:

```cmd
sugya.cmd run examples\hello.sugya
```

The Windows launcher uses the native MSVC toolchain and produces a native
Windows executable. It does not invoke WSL or a Unix compatibility layer.

Use `sugya.cmd` for all Windows commands:

```cmd
sugya.cmd asm examples\hello.sugya
sugya.cmd build examples\hello.sugya
sugya.cmd run examples\hello.sugya -O
```

`build` creates `examples\hello.exe`. `run` returns the exit status of the
program.

## 4. Create your first program

Create `hello.sugya`:

```text
לשנא דארמית
יהא שם ליהוי "עולם"
תא שמע("שלום " צרף שם)
```

Run it:

```sh
./sugya run hello.sugya
```

Output:

```text
שלום עולם
```

The first line, `לשנא דארמית`, selects word syntax. It must appear exactly at
the beginning of the file. Without that header, the compiler accepts the older
classic syntax.

## 5. Understand the basic language

Sugya uses one statement per line. Indentation is optional.

### Variables

Declare a variable with `יהא` and assign it with `ליהוי`:

```text
יהא גיל ליהוי 35
גיל ליהוי גיל אוסיף 1
```

`גיל אוסיף 1` and `גיל בציר 1` on their own are short for this kind of change.

Variables keep their inferred type. A variable cannot later change between
integer and text.

### Constants

Declare a value that never changes with `קבוע`:

```text
קבוע רוחב ליהוי 400
קבוע אמצע ליהוי רוחב פליג 2
```

Giving it another value is a compile error. A constant of the main program is
also known inside functions, unlike a variable, if its value is made only of
numbers, text, operators and other such constants. `קבוע` fixes the name, not
what it refers to: the fields of a constant object and the elements of a constant
array can still change.

### Integers

The word syntax uses:

| Meaning | Word |
|---|---|
| add | אוסיף |
| subtract or negate | בציר |
| multiply | זימני |
| divide | פליג |
| remainder | שיורא |
| equal | שוי |
| not equal | שאני |
| greater than | טפי |
| less than | זוטר |
| and | ובהדי |
| or | או |
| not | לא |

Number words from zero to ten are:

```text
אפס חד תרין תלת ארבע חמש שית שבע תמני תשע עשר
```

Decimal digits are also accepted.

### Text

Text uses double quotes:

```text
יהא שמא ליהוי "אביי"
```

Use `צרף` to join text and integers:

```text
יהא גיל ליהוי 35
תא שמע("גילי הוא " צרף גיל)
```

The result is a new UTF-8 string.

Text is a built-in class with methods. Text never changes in place: a method
returns a new value.

| Expression | Result |
|---|---|
| `ש[נ]` | the character at position `נ`, as text |
| `ש.מנין()` | length in characters |
| `ש.קטע(מ, עד)` | part from position `מ` up to, not including, `עד` |
| `ש.מקום(חלק)` | first position of `חלק`, or -1 |
| `ש.מכיל(חלק)` | whether `ש` contains `חלק` |
| `ש.פותח(חלק)`, `ש.מסיים(חלק)` | whether `ש` starts or ends with `חלק` |
| `ש.החלף(ישן, חדש)` | every `ישן` replaced by `חדש` |
| `ש.קצוץ()` | no spaces, tabs or newlines at either end |
| `ש.הפוך()` | characters in reverse order |
| `ש.כפול(נ)` | `ש` repeated `נ` times |
| `ש.מספר()` | the integer written in `ש` |
| `ש.חלק(מפריד)` | split into a `סדרא מילתא`; `""` splits into characters |
| `ש.חבר(סדרא)` | join a `סדרא מילתא`, with `ש` between the elements |

```text
יהא שמות ליהוי " אביי, רבא ".קצוץ().חלק(", ")
תא שמע(" | ".חבר(שמות))
```

Compare text with `שוי`, `שאני`, `טפי`, `זוטר` and their `או שוי` forms. Order
follows Unicode code points, so `"א" זוטר "ב"`.

Positions start at 0 and count Unicode code points, so a vowel point or combining
mark counts separately. A position outside the text, a negative repeat count, an
empty `ישן`, or `מספר` on text that is not an integer stops the program with an
error.

See [examples/text.sugya](examples/text.sugya).

### Printing

Print an integer or text expression:

```text
תא שמע(12)
תא שמע("שלמא עלמא")
```

Print the rest of a line literally with:

```text
תא שמע מילתא This text is printed as written
```

### Input

Read a signed integer with `בעי()`:

```text
יהא מספר ליהוי בעי()
תא שמע(מספר)
```

### Windows and components (macOS)

`כוותא` opens a window that the program paints itself. The loop body describes
the whole window, and runs again after every key press or mouse event:

```text
לשנא דארמית
יהא מנין ליהוי 0
כוותא.התחל("מנין", 300, 120)
כל כמה ד כוותא.פעיל() {
    כוותא.כתוב("מנין: " צרף מנין, 20, 20, 24)
    אי כוותא.כפתור("אוסיף", 20, 70, 120, 34) {
        מנין ליהוי מנין אוסיף 1
    }
}
```

| Call | Meaning |
|---|---|
| `כוותא.התחל(כותרת, רוחב, גובה)` | open the window; once per program |
| `כוותא.פעיל()` | show the frame and wait for input; 0 once closed |
| `כוותא.צבע(אדום, ירוק, כחול)` | color for what follows, 0 to 255 each |
| `כוותא.מלבן(א, ב, רוחב, גובה)` | filled rectangle |
| `כוותא.כתוב(מילתא, א, ב, גודל)` | text, with its top left corner at `א`, `ב` |
| `כוותא.רוחב(מילתא, גודל)` | width of text, for aligning it |
| `כוותא.אופקי()`, `כוותא.אנכי()` | mouse position |
| `כוותא.נלחץ(א, ב, רוחב, גובה)` | whether the area was just clicked |
| `כוותא.כפתור(שם, א, ב, רוחב, גובה)` | button; 1 when clicked |
| `כוותא.שדה(מילתא, א, ב, רוחב, גובה)` | text field; returns the edited text |

Positions start at the top left corner. Each frame starts white, with black as
the color.

A component is a function that draws, and returns what happened. Pass its state
in and store the result, as with the switch in
[examples/window.sugya](examples/window.sugya).

The window waits for input, so there is no animation yet. Its size is fixed.

## 6. Conditions and loops

### If and else

```text
אי מספר טפי 0 {
    תא שמע("חיובי")
} ואי לאו {
    תא שמע("לא חיובי")
}
```

The opening brace may be on the header or the next line.

### While loop

```text
יהא נ ליהוי 0
כל כמה ד נ זוטר 5 {
    תא שמע(נ)
    נ ליהוי נ אוסיף 1
}
```

Inside a loop:

- `זיל` starts the next iteration
- `פוק` exits the loop

See [examples/loops.sugya](examples/loops.sugya).

## 7. Functions

Declare a function with `מהלך`:

```text
מהלך חשב(א, ב) {
    הדר א זימני ב
}

תא שמע(חשב(5, 3))
```

Functions:

- accept up to six arguments
- return an integer by default
- may call themselves
- may call functions declared later
- have their own local variables

Use `הדר` to return a value. Falling through an integer function returns zero.

For typed parameters and returns, write the type before the name:

```text
מהלך אדם שכן(אדם א, מילתא שם) {
    הדר אדם(שם, א.בית)
}
```

Supported types are:

- `מנינא` — integer
- `מילתא` — text
- a class name — object reference
- `סדרא` followed by one of these — array reference

An untyped parameter or function is integer.

See [examples/functions.sugya](examples/functions.sugya) and
[examples/nested.sugya](examples/nested.sugya).

## 8. Classes and objects

Declare a class with `מינא`. Its typed fields define a positional constructor:

```text
מינא אדם(מילתא שמא, מנינא גיל) {
    מהלך יוםהולדת() {
        דידי.גיל ליהוי דידי.גיל אוסיף 1
        הדר דידי.גיל
    }

    מהלך הצג() {
        תא שמע(דידי.שמא צרף " בן " צרף דידי.גיל)
    }
}
```

Construct an instance:

```text
יהא א ליהוי אדם("אביי", 30)
א.הצג()
א.יוםהולדת()
```

`דידי` refers to the current instance.

Object assignment creates a shared reference:

```text
יהא א ליהוי אדם("אביי", 30)
יהא ב ליהוי א
```

`א` and `ב` refer to the same object. Changing one changes the other.

The runtime automatically reference-counts strings, objects and arrays. A shared
object is freed only after the last reference is released.

See [examples/people.sugya](examples/people.sugya) and
[examples/alias.sugya](examples/alias.sugya).

### Arrays

`סדרא` is a built-in class for arrays that can grow. Every element has the same
type: integer, text or a class.

```text
יהא שמות ליהוי ["אביי", "רבא"]
יהא נקודות ליהוי סדרא מנינא(10)
יהא אנשים ליהוי סדרא אדם()

שמות.הוסף("הלל")
שמות[0] ליהוי "רב"
תא שמע(שמות[0] צרף " " צרף שמות.מנין())
```

- `[...]` creates an array from its elements. It cannot be empty.
- `סדרא מנינא()` creates an empty array. A length in the parentheses creates
  zeros, or empty text for `סדרא מילתא`. Arrays of objects always start empty.
- `א[נ]` reads or assigns an element. The first is number 0.
- `א.מנין()` returns the length.
- `א.הוסף(ערך)` adds an element at the end and returns the new length.
- `א.שלוף()` removes the last element and returns it.

An array is a shared reference, like an object. An index outside the array, a
negative length, or `שלוף` on an empty array stops the program with an error.

Arrays can be variables, fields, parameters and return values. They cannot be
printed, joined, compared or placed inside another array. A literal must fit on
one line. `סדרא` is a reserved word.

See [examples/arrays.sugya](examples/arrays.sugya).

### Current object limitations

The current implementation supports:

- classes
- generated positional constructors
- instance methods
- public fields
- shared object references
- automatic reference counting
- object fields and object arguments/returns with typed signatures
- arrays of integers, text and objects

The current implementation does not yet support:

- custom constructors
- inheritance
- polymorphism
- private fields
- interfaces

## 9. Use the launcher

```sh
./sugya help
```

| Command | Purpose |
|---|---|
| `run file.sugya` | compile and run; `./sugya file.sugya` is a shortcut |
| `build file.sugya` | create a native executable |
| `asm file.sugya` | print the generated assembly |
| `check file.sugya...` | report errors in one or more files without running them |
| `new file.sugya` | create a starter program |
| `help`, `version` | show help or the version |

`sugya.cmd` on Windows currently supports only `run`, `build`, `asm` and `-O`.

To use `sugya` from any directory, link it into a directory on your `PATH`:

```sh
ln -s "$PWD/sugya" ~/.local/bin/sugya
```

### Run

```sh
./sugya run file.sugya
```

Compile, link, and execute a program.

### Generate assembly

```sh
./sugya asm file.sugya
```

Print the generated assembly to stdout.

To save it:

```sh
./sugya asm file.sugya > file.s
```

### Build

```sh
./sugya build file.sugya
```

Create a native executable beside the source file. For `hello.sugya`, the
output is `hello`.

Choose another output with `-o`. An existing output is replaced only with
`--force`. Both options also work with `asm`.

```sh
./sugya build file.sugya -o program --force
```

### Check

```sh
./sugya check examples/*.sugya
```

The exit status is 1 if any file has an error.

### Optimized output

Add `-O` to `run`, `asm`, `build`, or `check`:

```sh
./sugya run file.sugya -O
./sugya asm file.sugya -O
./sugya build file.sugya -O
```

The optimizer performs simple peephole rewrites. Use the optimized command
when testing generated code, but run the normal test suite as well.

### Choose a target architecture

The launcher normally builds for the host architecture. On macOS, you can
select the other supported architecture:

```sh
SUGYA_ARCH=arm64 ./sugya run file.sugya
SUGYA_ARCH=x86_64 ./sugya run file.sugya
./sugya run file.sugya --arch arm64
```

The accepted target values are `arm64` and `x86_64`.

## 10. Use the VS Code extension

The repository includes a VS Code extension in
[vscode-sugya](vscode-sugya).

It provides:

- `.sugya` language recognition
- syntax highlighting
- snippets
- right-to-left editing
- compiler diagnostics on save
- run, build, check, and assembly commands
- compiler selection from the status bar

To try it:

1. Open the repository in VS Code.
2. Run `Developer: Install Extension from Location...`.
3. Select the `vscode-sugya` directory.
4. Open a `.sugya` file.

The extension looks for the `sugya` launcher in the workspace, beside the
current file, and on the `PATH`. To use another one, click `Sugya` in the
status bar or run `Sugya: Select Compiler`, then browse to it. This saves the
setting:

```json
{
  "sugya.compilerPath": "/absolute/path/to/sugya"
}
```

On Windows the extension uses `sugya.cmd`. Start VS Code from an x64 Native
Tools Command Prompt so that `cl` and `ml64` are available.

See [vscode-sugya/README.md](vscode-sugya/README.md) for all extension
settings.

## 11. Run the tests

Run the default regression suite:

```sh
sh test.sh
```

Run the optimized suite:

```sh
OPT=-O sh test.sh
```

Test the launcher itself on macOS or Linux:

```sh
sh test-cli.sh
```

On Windows, start Git Bash from an x64 Native Tools Command Prompt and run the
same commands. The suite then uses `cl` and `ml64`.

The tests compile temporary programs, link them with `runtime.c`, execute
them, verify expected output, and check invalid programs for errors.

## 12. Debug a program

To inspect compiler errors, run the launcher directly:

```sh
./sugya asm file.sugya
```

Compiler errors include the source line:

```text
קשיא בשורה 12 — ...
```

To inspect reference-count behavior:

```sh
SUGYA_TRACE=1 ./sugya run examples/alias.sugya
```

Trace output is written to stderr and shows allocations, retains, releases,
and final frees.

## 13. Project files

| File | Purpose |
|---|---|
| `sugya.cpp` | C++ compiler and assembly emitter |
| `runtime.c` | Allocation, reference counting, text, arrays, input, and printing |
| `window.m` | The `כוותא` window, for macOS |
| `sugya` | Command-line interface for macOS and Linux |
| `sugya.cmd` | Native Windows launcher using `cl` and `ml64` |
| `test.sh` | Regression test suite |
| `test-cli.sh` | Tests for the `sugya` command |
| `examples/` | Runnable language examples |
| `tutorials/` | Lessons and tutorial source files |
| `vscode-sugya/` | VS Code language extension |
| `DEVELOPMENT.md` | Architecture and contributor guide |

## 14. Next steps

- Follow the [tutorials](tutorials/README.md).
- Read [DEVELOPMENT.md](DEVELOPMENT.md) before changing the compiler.
- Run both test commands after any language or runtime change.
