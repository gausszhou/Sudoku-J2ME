# Sudoku J2ME

A Sudoku game for feature phones by [John Woodell](https://github.com/woodie)
(Netpress.com), written for the Nokia 3310 3G. The board and keypad take up the
full screen, with larger fonts than other J2ME Sudoku apps.

This fork adds a readable application icon and release v0.1.0.

## Download v0.1.0

- [JAR](dist/SudokuJ2ME-0.1.0.jar)
- [JAD](dist/SudokuJ2ME-0.1.0.jad)
- [ZIP (JAR + JAD)](dist/SudokuJ2ME-0.1.0.zip)

## Screenshots

<img width="50%" src="docs/main.jpg" valign="top">
<img width="50%" src="docs/menu.jpg" valign="top">

## Build

You need a JDK with `javac` and `jar` (set `JAVA_HOME` if they are not on
`PATH`), plus CLDC 1.1 and MIDP 2.0 API jars:

```sh
CLDC_JAR=/path/to/cldc11.jar \
MIDP_JAR=/path/to/midp21.jar \
./build.sh
```

Optional extra API jars (for example JSR-75) can be passed in `JSR75_JARS` as
a colon-separated list. The script compiles `src/*.java`, lowers the class
file version to 48 for older devices/emulators, copies `res/` to the JAR root,
and writes `dist/SudokuJ2ME-<version>.{jar,jad,zip}`. It does not launch an
emulator.

## License

[MIT](LICENSE). Original work Copyright (c) 2019 John Woodell.
