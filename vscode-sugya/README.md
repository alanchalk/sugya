# Sugya VS Code Extension

This extension adds Sugya language support to VS Code.

## Features

- Syntax highlighting for `.sugya` files
- Word-mode and classic-mode keyword highlighting
- Snippets for classes, functions, conditions, loops, and printing
- Right-to-left editor direction for `.sugya` files
- Compiler diagnostics on save
- Commands to run, build, check, and inspect generated assembly
- Compiler selection from the status bar
- A Run button in the editor title bar
- Optional `-O` compilation

## Setup

The extension does not include the compiler. Download or clone the
[Sugya repository](https://github.com/yoirchalks/sugya) and follow its README
to set up the `sugya` launcher. The extension looks for the launcher in the
workspace, beside the current file, and on the `PATH`.

To choose a compiler yourself, open a `.sugya` file and click `Sugya` in the
status bar, or run `Sugya: Select Compiler` from the command palette. Pick a
detected compiler or browse to the `sugya` file. Your projects can then be in
any directory.

The choice is saved in the `sugya.compilerPath` setting, which you can also
edit:

```json
{
  "sugya.compilerPath": "/absolute/path/to/sugya"
}
```

On Windows the extension runs `sugya.cmd` instead. Start VS Code from an x64
Native Tools Command Prompt so that `cl` and `ml64` are available.

The launcher must be able to find `sugya.cpp` and `runtime.c` beside it.

The extension sets `editor.rtl` to `true` only for the `sugya` language. If a
workspace or user setting explicitly overrides it, that explicit setting wins.

## Commands

Use the command palette with a `.sugya` file active:

- `Sugya: Select Compiler`
- `Sugya: Run Current File`
- `Sugya: Show Generated Assembly`
- `Sugya: Build Current File`
- `Sugya: Check Current File`

Enable optimized compilation with:

```json
{
  "sugya.optimized": true
}
```

Diagnostics can be disabled with:

```json
{
  "sugya.checkOnSave": false
}
```

## Development

From this directory:

```sh
npm run check
```

To try the extension, open the repository in VS Code, choose
`Developer: Install Extension from Location...`, and select this directory.
