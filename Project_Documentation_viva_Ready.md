# ERROR VISUALIZAR: Enhancing Compiler Human Connect
## COMPREHENSIVE PROJECT REPORT & VIVA GUIDE

---

### 1. TITLE PAGE

**Project Title:** ERROR VISUALIZAR: Enhancing Compiler Human Connect  
**Field:** Compiler Design and Implementation  
**Team Name:** [Your Team Name]  
**Team Members:** [Your Name / Team Members]  
**Date:** April 2026  

---

### 2. ABSTRACT

Traditional compilers often provide cryptic or vague error messages that make debugging difficult for students and developers. **ERROR VISUALIZAR** is a specialized compiler front-end designed to bridge the gap between machine-level syntax checking and human understanding. It focuses on high-precision error localization and visualization. By using a combination of **Flex** for lexical analysis and **Bison** for syntax/semantic analysis, the project identifies errors and visually points to the exact coordinate (line and column) using a `^` pointer. This approach significantly reduces the time spent in the "Error-Fix-Recompile" cycle.

---

### 3. INTRODUCTION

#### What is a Compiler?
A compiler is a complex software system that translates high-level programming language (like C, Java) into a low-level language (like Assembly or Machine Code) that a processor can execute.

#### Why Traditional Error Messages are Bad
Most basic compilers simply output the line number and a short message (e.g., `error at line 10: expected ';').` However, if a line is long or contains multiple expressions, the user still has to hunt for the exact spot. Furthermore, semantic errors (like using a variable before declaring it) are often reported far from where the actual mistake happened.

#### Problem Statement
Modern IDEs provide "red squiggly lines," but building this logic into the compiler core is essential for CLI-based development and educational purposes. The problem is to create a compiler that communicates "where" and "why" an error occurred in a visually intuitive way.

#### Objective of Project
1. To build a robust lexical and syntax analyzer for a subset of the C language.
2. To implement a **Symbol Table** for semantic consistency.
3. To develop a custom **Error Visualization System** that uses pointer notation (`^`) to highlight errors.

---

### 4. BASICS OF COMPILER DESIGN (THEORY)

#### Lexical Analysis (Scanning)
The first phase of a compiler. It reads the source code character by character and groups them into meaningful sequences called **Tokens**.
*   **Token:** A category (e.g., KEYWORD, IDENTIFIER, OPERATOR).
*   **Lexeme:** The actual text (e.g., `int`, `myVar`, `+`).

#### Syntax Analysis (Parsing)
The second phase where tokens are arranged into a tree structure (Parse Tree/AST) according to a set of rules called **Grammar**. It checks if the structure of the code is valid (e.g., if every `(` has a matching `)`).

#### Semantic Analysis
The "logical" check. It ensures that the program makes sense beyond just structure. It checks for:
*   Variable declaration before use.
*   Type compatibility (e.g., adding a string to an integer).
*   Division by zero.

#### Symbol Table
A data structure (usually a Hash Table or Array) used by the compiler to store information about identifiers (variables, functions). It tracks their name, type, and scope.

---

### 5. TECHNOLOGIES USED

*   **Flex (Fast Lexical Analyzer):** A tool for generating scanners. It takes a `.l` file with regular expressions and generates C code that recognizes tokens.
*   **Bison:** A general-purpose parser generator. It converts a context-free grammar (`.y` file) into a deterministic LR or LALR parser.
*   **C Language:** The core implementation language for the symbol table, error logic, and the generated lexer/parser.
*   **GCC / MinGW:** The compiler used to compile our C source code into a final executable (`compiler.exe`).

---

### 6. SYSTEM ARCHITECTURE

The project follows a modular pipeline:

1.  **Source Code (.c file):** The input program written by the user.
2.  **Lexical Analyzer (Flex):** Scans the input, tracks line and column numbers, and returns tokens.
3.  **Syntax Analyzer (Bison):** Receives tokens, builds the parse tree, and verifies grammar rules.
4.  **Symbol Table Manager:** Stores variable information during the declaration phase.
5.  **Semantic Checker:** Validates logic (declaration checks, zero-division).
6.  **Error Handler:** If any phase fails, it intercepts the error and invokes the **Visualizer**.
7.  **Error Output:** Prints the line, the message, and the `^` pointer.

---

### 7. WORKING OF EACH MODULE

#### A. Lexical Analyzer (Flex)
The lexer uses Regular Expressions (regex) to identify tokens.
*   **Tokens Generated:** Keywords (`int`, `float`, `return`), Identifiers (`[a-zA-Z_][a-zA-Z0-9_]*`), and Operators.
*   **Line/Column Tracking:** We use `%option yylineno` and a global `column` variable to track the exact position of every character.

#### B. Syntax Analyzer (Bison)
The parser uses a Context-Free Grammar (CFG). It works in a **Bottom-Up (LR)** manner.
*   It uses a stack to "Shift" tokens and "Reduce" them to grammar symbols.
*   **Error Recovery:** Uses the `error` token to skip bad statements and continue parsing the rest of the file.

#### C. Semantic Analysis
This is implemented via "Action Code" inside Bison rules.
*   **Symbol Table Structure:** An array of structures containing `name`, `type`, and `initialized` flag.
*   **Detection:** When a variable is used, we call `lookup_symbol()`. If not found, a "Semantic Error: Undeclared Variable" is triggered.

#### D. Error Handling System
Errors are categorized into:
1.  **Lexical:** Unrecognized characters (e.g., `@`, `$`).
2.  **Syntax:** Unexpected tokens (e.g., `int x = ;`).
3.  **Semantic:** Logical issues (e.g., double declaration).

#### E. Error Visualization
The core "Connect" feature. When an error is reported:
1.  The compiler re-opens the source file.
2.  It seeks to the line where the error occurred.
3.  It prints that line.
4.  It prints spaces/tabs until the `column` index and then prints `^`.

---

### 8. CODE EXPLANATION

#### File: `lexer.l` (The Scanner)
*   **Purpose:** To tokenize the input and maintain position data.
*   **Key Logic:**
    ```c
    #define YY_USER_ACTION { \
        yylloc.first_line = yylineno; \
        yylloc.first_column = column; \
        column += yyleng; \
    }
    ```
    *   `YY_USER_ACTION` is a macro that runs before every rule. It updates the location coordinates (`yylloc`) which Bison uses.
    *   `yylineno`: Built-in Flex variable for current line.
    *   `column`: Custom variable we increment by `yyleng` (length of token).

#### File: `parser.y` (The Parser)
*   **Purpose:** Defines the language structure.
*   **Key Grammar Rule:**
    ```yacc
    declaration: type ID SEMI {
        insert_symbol($2, $<str>1, 0, @2.first_line, @2.first_column);
    }
    ```
    *   When a declaration is matched, it calls `insert_symbol`.
    *   The `@2` notation refers to the location of the 2nd symbol (`ID`).

#### File: `symbol_table.c`
*   **Purpose:** Global registry of variables.
*   **Key Functions:**
    *   `lookup_symbol(name)`: Searches the array for an existing variable.
    *   `insert_symbol(...)`: Adds a variable or reports "Duplicate declaration" if already exists.

#### File: `error_handler.c`
*   **Purpose:** The visual engine.
*   **Function: `print_error_line(line, col)`:**
    *   Uses `fgets` to find the specific line in the source file.
    *   Prints a loop of spaces based on the `col` value to align the `^`.

#### File: `main.c`
*   **Purpose:** Entry point.
*   **Logic:** Opens the file, calls `yyparse()`, and checks the `has_errors` flag to print the final status.

---

### 9. GRAMMAR EXPLANATION (VIVA ESSENTIALS)

Our grammar follows these rules:
1.  **Program:** Starts with `int main() { ... }`.
2.  **Declaration:** `type ID ;` or `type ID = expr ;`.
3.  **Assignment:** `ID = expr ;`.
4.  **Expressions:** Handles `+`, `-`, `*`, `/` with proper precedence (Factors → Terms → Expressions).

#### Shift-Reduce Concept:
*   **Shift:** Pushing a token from the input onto the parser stack.
*   **Reduce:** When the top of the stack matches the right-hand side of a rule, it is replaced by the left-hand side (e.g., `ID` reduces to `factor`).

---

### 10. SAMPLE INPUTS & OUTPUTS

#### Correct Input:
```c
int main() {
    int x = 10;
    int y = 20;
    return x + y;
}
```
**Output:** `Compilation successful!`

#### Syntax Error (Missing Semicolon):
```c
int main() {
    int x = 10
    return x;
}
```
**Output:**
```
Error (Syntax) at line 3, column 5: syntax error, unexpected RETURN, expecting SEMI
    return x;
    ^
```

#### Semantic Error (Undeclared Variable):
```c
int main() {
    int x = 10;
    return x + z;
}
```
**Output:**
```
Error (Semantic) at line 3, column 16: Undeclared variable 'z'
    return x + z;
               ^
```

---

### 11. TESTING & VALIDATION

We used **White-box testing** (checking code logic) and **Black-box testing** (checking outputs for various inputs).
*   **Test Case 1:** Nested expressions `(a + b) * c`.
*   **Test Case 2:** Variable re-declaration error.
*   **Test Case 3:** Empty main function.
*   **Test Case 4:** Division by zero in expressions.

---

### 12. CHALLENGES FACED

1.  **Flex + Bison Integration:** Synchronizing the column number between the lexer and the parser required using the `YY_USER_ACTION` macro and the `%locations` directive in Bison.
2.  **Grammar Conflicts:** Resolved **Shift/Reduce conflicts** by defining operator precedence (`%left PLUS MINUS`).
3.  **Error Pointer Logic:** Handling `\t` (tabs) was tricky because a tab takes 1 character in the string but 4-8 spaces on screen. We adjusted the visualizer to print a tab if the source line had a tab.

---

### 13. FUTURE SCOPE

1.  **GUI Integration:** A desktop application where the code turns red as you type.
2.  **Web Compiler:** Using WebAssembly to run this compiler directly in the browser.
3.  **Optimization Phase:** Adding a module to simplify expressions (e.g., `2 + 3` becomes `5`).

---

### 14. VIVA QUESTIONS & ANSWERS

1.  **Q: What is a Compiler?**
    *   A: It is a translator that converts high-level source code into machine-readable object code.
2.  **Q: Difference between a Lexer and a Parser?**
    *   A: Lexer groups characters into tokens; Parser groups tokens into a hierarchical structure based on grammar rules.
3.  **Q: What is the role of the Symbol Table?**
    *   A: It stores information about identifiers (name, type, scope) to facilitate semantic checks.
4.  **Q: What is a Semantic Error?**
    *   A: An error that is syntactically correct but logically wrong, such as adding an integer to a pointer or using an undefined variable.
5.  **Q: Why use Flex and Bison?**
    *   A: They automate the generation of scanners and parsers, which are complex and error-prone to write manually.
6.  **Q: What is `yylval`?**
    *   A: It is a global variable used to pass the value of a token (like the actual string or number) from the Lexer to the Parser.
7.  **Q: What is `yylloc`?**
    *   A: It is a structure used to pass location information (line and column numbers) from the Lexer to the Parser.
8.  **Q: What is a Shift-Reduce conflict?**
    *   A: It occurs when the parser doesn't know whether to shift a new token onto the stack or reduce the existing stack contents to a grammar rule.
9.  **Q: How does your project visualize errors?**
    *   A: It stores coordinates in the lexer, and in the error handler, it prints the specific line from the source file followed by a `^` at the exact column.
10. **Q: What is `yyleng`?**
    *   A: It is a Flex variable that stores the length of the current token matched.
11. **Q: What is a Lexeme?**
    *   A: The actual string of characters in the source code that matches a token's pattern.
12. **Q: What does `yyparse()` do?**
    *   A: It is the main function generated by Bison that starts the parsing process.
13. **Q: What is the purpose of `yylex()`?**
    *   A: It is the function generated by Flex that the parser calls to get the next token.
14. **Q: What is Left Recursion?**
    *   A: When a grammar rule refers to itself as the first symbol on the right side. Bison handles this well, but top-down parsers don't.
15. **Q: What is `yyerrok`?**
    *   A: A Bison macro used in error rules to tell the parser that it has successfully recovered from an error.
16. **Q: What is a Token?**
    *   A: An abstract category for a set of lexemes (e.g., `ID` for variable names).
17. **Q: Can Bison handle ambiguous grammars?**
    *   A: Yes, using precedence and associativity rules like `%left` or `%right`.
18. **Q: What is the difference between a Compiler and an Interpreter?**
    *   A: A compiler translates the whole program at once; an interpreter translates and executes line by line.
19. **Q: What is 'Division by Zero' in your project?**
    *   A: It is a semantic error caught during the parsing of expressions when the divisor is a constant `0`.
20. **Q: What is the benefit of your project for a student?**
    *   A: It provides precise visual feedback, making it easier to learn syntax rules and debug logical mistakes.

---

### 15. CONCLUSION

Through this project, I have successfully built a functional compiler front-end that prioritizes human-centric error reporting. I learned how to integrate automated tools like Flex and Bison with custom C logic for the symbol table and error visualization. This project demonstrates that the "Human Connect" in compiler design is just as important as the efficiency of the translation process.
