# TinyBasic to C

This is a limited implementation of TinyBasic I build to learn about
the Lex and Yacc tools. It will translate TinyBasic into C source.

## Building

Run the `make` command to build the `tbc` compiler.

If you don't have `flex` or `bison` on your system you can either install
them or edit the Makefile to specify alternatives like `lex` and `yacc`.

## Usage

The `tbc` command requires one parameter - the name of the Basic file to compile.

`./tbc examples/hello.bas`

By default the output is written to standard output. To write to a specific file
use the `-o` option:

`./tbc -o hello.c examples/hello.bas`
