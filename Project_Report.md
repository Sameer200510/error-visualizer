# Error Visualizer Compiler - Deep Project Report

## 1. Introduction and Theory
Compiler construction involves several phases to translate high-level source code into machine code. The initial phases are:
- **Lexical Analysis (Scanner):** Converts a stream of characters into a stream of tokens.
- **Syntax Analysis (Parser):** Constructs a parse tree based on the grammar rules to ensure structural correctness.
- **Semantic Analysis:** Checks for meaning, such as variable declarations, type checking, and scope rules.

**Project Objective:** This project is a C-based compiler front-end that performs lexical, syntax, and semantic analysis. Its standout feature is the **Error Visualizer**, which doesn't just state the error, but visually points to the exact column where the error occurred using a `^` symbol, much like modern compilers (e.g., Clang, Rust).

## 2. Project Architecture
The project is modularized into several components:
1. **Lexer (`lexer.l`):** Built using **Flex**. It reads the source code, ignores whitespace, and identifies tokens like `INT`, `ID`, `NUM_INT`, etc. It tracks line (`yylineno`) and column numbers for precise error reporting.
2. **Parser (`parser.y`):** Built using **Bison**. It defines the Context-Free Grammar (CFG) for our subset of the C language. It handles syntax errors and triggers semantic checks.
3. **Symbol Table (`symbol_table.c` / `.h`):** A data structure that stores declared variables, their types, and initialization status to prevent duplicate declarations and usage of undeclared variables.
4. **Error Handler (`error_handler.c` / `.h`):** The core module responsible for printing the line of code containing an error and placing a `^` exactly at the column where the error was detected.
5. **Main (`main.c`):** The driver program that opens the input file and calls `yyparse()`.

## 3. The Grammar (BNF / Context-Free Grammar)
The language recognized by this compiler is a subset of C, specifically allowing a `main` function with variable declarations, assignments, and basic arithmetic.

```bnf
<program>    ::= <type> "main" "(" ")" <block>
<block>      ::= "{" <statements> "}"
<statements> ::= <statement> <statements> | ε
<statement>  ::= <declaration> | <assignment> | "return" <expr> ";"
<declaration>::= <type> <ID> ";" | <type> <ID> "=" <expr> ";"
<assignment> ::= <ID> "=" <expr> ";"
<type>       ::= "int" | "float"
<expr>       ::= <expr> "+" <term> | <expr> "-" <term> | <term>
<term>       ::= <term> "*" <factor> | <term> "/" <factor> | <factor>
<factor>     ::= <ID> | <NUM_INT> | <NUM_FLOAT> | "(" <expr> ")"
```

## 4. Detailed Code Explanation (Viva Preparation)

### 4.1. `lexer.l` (Lexical Analyzer)
This file defines the regular expressions for our tokens.
- **Line 7 (`int column = 1;`):** Initializes a global variable to track the current column number.
- **Line 9-13 (`#define YY_USER_ACTION`):** A Flex macro that executes before every matched rule. It updates `yylloc.first_line` and `yylloc.first_column` so that Bison knows exactly where each token starts. It also increments the `column` counter by the length of the matched token (`yyleng`).
- **Line 22-24:** Rules to ignore whitespace and reset the column counter when a newline `\n` or `\r\n` is encountered.
- **Line 26-30:** Keyword matching (e.g., `"int" { return INT; }`).
- **Line 31-34:** Matches integers, floats, and identifiers. It uses `strdup(yytext)` to save the actual string value into `yylval.str` so the parser can know the variable's name or number's value.
- **Line 49-53:** The catch-all rule (`.`). If an unrecognized character is found, it calls `report_error` and flags a "Lexical" error using the precise line and column.

### 4.2. `parser.y` (Syntax Analyzer)
This file uses Bison to parse tokens according to the grammar rules.
- **Line 17-19 (`%union`):** Defines the types of values tokens can hold. Here, we use `char* str` to hold string values (like variable names).
- **Line 21-22 (`%token`):** Declares all the tokens received from the lexer.
- **Line 30-33 (`program:`):** The starting rule. It expects a type, `main`, `()`, and a block. If the structure is invalid, it catches it with the `error` token and calls `yyerror`.
- **Line 51-59 (`declaration:`):** Handles variable declarations.
  - When `type ID SEMI` is matched, it calls `insert_symbol()` to add the variable to the Symbol Table, passing the line and column (`@2.first_line`, `@2.first_column`) for error tracking.
- **Line 61-67 (`assignment:`):** Handles assignments.
  - It calls `check_declaration()` to ensure the variable was declared before assignment.
- **Line 81-89 (`term:`):** Handles multiplication and division.
  - For division (`term DIV factor`), it includes a **Semantic Check** (Line 83): If the divisor is "0" or "0.0", it raises a "Division by zero" error via `report_error`.
- **Line 91-99 (`factor:`):** Handles IDs and Numbers. For IDs, it verifies declaration (`check_declaration`).
- **Line 103-105 (`yyerror`):** The default function called by Bison on syntax errors. It bridges Bison's error handling with our custom `report_error` function, passing `yylloc` details.

### 4.3. `error_handler.c` (The Visualizer)
This is the heart of the "Error Visualizer".
- **Line 6-7:** Global variables to hold the current file name and an error flag.
- **Line 9-32 (`print_error_line`):**
  - Opens the source file again using `fopen`.
  - Loops through the lines using `fgets` until it reaches the line where the error occurred (`cur == line`).
  - Prints the exact line of code (Line 18).
  - Uses a `for` loop (Line 22-25) to print spaces (or tabs) up to `col - 1`.
  - Finally prints the `^` symbol exactly beneath the token that caused the error (Line 26).
- **Line 34-38 (`report_error`):** Prints the formatted error message containing the error type, line, column, and description, then calls `print_error_line` to display the visualizer.

### 4.4. `symbol_table.c` (Semantic Checks)
Manages a list of declared variables to enforce semantic rules.
- **Line 9-14 (`Symbol` struct):** Stores the variable's name, type, initialization status, and line of declaration.
- **Line 19-26 (`lookup_symbol`):** Iterates through `sym_table` to check if a variable name already exists.
- **Line 28-42 (`insert_symbol`):** Called during a declaration. It first uses `lookup_symbol`. If it exists, it calls `report_error` for "Duplicate declaration". Otherwise, it adds it to the table.
- **Line 44-50 (`check_declaration`):** Called during assignment or usage. If `lookup_symbol` returns -1 (not found), it reports an "Undeclared variable" error.

### 4.5. `main.c` (Entry Point)
- **Line 10-21:** Checks command-line arguments. It requires the source file name as `argv[1]`.
- **Line 12-17:** Assigns `current_filename` and opens the file, assigning it to `yyin` (the file pointer used by Flex).
- **Line 26 (`yyparse()`):** Starts the compilation process. This function internally calls `yylex()` repeatedly to get tokens until the file ends or an unrecoverable error occurs.
- **Line 28-32:** Checks the global `has_errors` flag (set in `error_handler.c`) to print either "Compilation successful!" or "Compilation failed with errors."
