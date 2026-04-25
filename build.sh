#!/bin/bash
echo "Building Error Visualizar Compiler..."
bison -d parser.y
flex lexer.l
gcc main.c lex.yy.c parser.tab.c symbol_table.c error_handler.c -o compiler

if [ $? -eq 0 ]; then
    echo "Build successful."
else
    echo "Build failed."
fi
