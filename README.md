# 🔍 Error Visualizer Compiler

A modular **C-based compiler front-end** with lexical, syntax, and semantic analysis — featuring a unique **error visualization** that points to the exact error location using a `^` symbol.

Includes a **Web UI** so you can run the compiler directly from your browser!

---

## ✨ Features

- **Lexical Analysis** — Tokenizes keywords, identifiers, operators, literals
- **Syntax Analysis** — Grammar-based parsing using Yacc/Bison
- **Semantic Analysis** — Type checking, undeclared variable detection
- **Error Visualization** — Points to exact error location with `^`
- **Web Interface** — Run compiler from browser via Node.js server
- **Cross-platform** — Build scripts for both Windows & Linux

---

## 📁 Project Structure

```
error_visualizar/
├── lexer.l           # Flex lexer - token scanning
├── parser.y          # Bison parser - grammar rules
├── main.c            # Compiler entry point
├── error_handler.c   # Error reporting with ^ pointer
├── error_handler.h
├── symbol_table.c    # Variable tracking
├── symbol_table.h
├── build.ps1         # Windows build script
├── build.sh          # Linux build script
├── test/             # Test C programs
│   ├── correct.c
│   ├── syntax_error.c
│   ├── lexical_error.c
│   ├── semantic_error.c
│   └── divide_zero.c
└── web-ui/           # Browser interface
    ├── server.js
    ├── package.json
    └── public/
        ├── index.html
        ├── style.css
        └── script.js
```

---

## 🚀 How to Run

### Build the Compiler (Windows)
```powershell
.\build.ps1
```

### Build the Compiler (Linux/Mac)
```bash
chmod +x build.sh && ./build.sh
```

### Run via Command Line
```bash
./compiler.exe test/syntax_error.c
```

### Run via Web UI
```bash
cd web-ui
npm install
npm start
# Open http://localhost:3000
```

---

## 🧪 Test Cases

| File | Error Type |
|------|-----------|
| `correct.c` | No errors ✅ |
| `syntax_error.c` | Missing semicolon |
| `lexical_error.c` | Invalid character |
| `semantic_error.c` | Undeclared variable |
| `divide_zero.c` | Division by zero |

---

## 🛠️ Requirements

- **flex** & **bison** (or **win_flex_bison** on Windows)
- **gcc**
- **Node.js** (for web UI)

---

Made with ❤️ by [Sameer200510](https://github.com/Sameer200510)and Team 404 Found

