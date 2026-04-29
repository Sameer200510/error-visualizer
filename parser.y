%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "symbol_table.h"
#include "error_handler.h"

int yylex();
void yyerror(const char *s);

// Global declarations needed to bridge Flex with Bison
extern int yylineno;
%}

%locations

%union {
    char* str;
}

%token <str> INT FLOAT RETURN MAIN ID NUM_INT NUM_FLOAT
%token PLUS MINUS MUL DIV ASSIGN SEMI COMMA LPAREN RPAREN LBRACE RBRACE

%type <str> factor term expr

%start program

%%

program:
    type MAIN LPAREN RPAREN block
    | error MAIN { yyerror("Invalid program structure"); yyerrok; }
    ;

block:
    LBRACE statements RBRACE
    ;

statements:
    statement statements
    | /* empty */
    ;

statement:
    declaration
    | assignment
    | RETURN expr SEMI
    | error SEMI { yyerrok; }
    ;

declaration:
    type ID SEMI {
        insert_symbol($2, $<str>1, 0, @2.first_line, @2.first_column);
    }
    | type ID ASSIGN expr SEMI {
        insert_symbol($2, $<str>1, 1, @2.first_line, @2.first_column);
        update_symbol_value($2, $4);
    }
    | type error SEMI { yyerror("Invalid variable declaration"); yyerrok; }
    ;

assignment:
    ID ASSIGN expr SEMI {
        check_declaration($1, @1.first_line, @1.first_column);
        update_symbol_value($1, $3);
    }
    | ID ASSIGN error SEMI { yyerror("Invalid assignment structure"); yyerrok; }
    ;

type:
    INT { $<str>$ = "int"; }
    | FLOAT { $<str>$ = "float"; }
    ;

expr:
    expr PLUS term { 
        double v1 = atof($1);
        double v2 = atof($3);
        char buf[50];
        sprintf(buf, "%g", v1 + v2);
        $<str>$ = strdup(buf);
    }
    | expr MINUS term { 
        double v1 = atof($1);
        double v2 = atof($3);
        char buf[50];
        sprintf(buf, "%g", v1 - v2);
        $<str>$ = strdup(buf);
    }
    | term { $<str>$ = $1; }
    ;

term:
    term MUL factor { 
        double v1 = atof($1);
        double v2 = atof($3);
        char buf[50];
        sprintf(buf, "%g", v1 * v2);
        $<str>$ = strdup(buf);
    }
    | term DIV factor {
        if ($3 != NULL && (atof($3) == 0)) {
            report_error("Semantic", @3.first_line, @3.first_column, "Division by zero is not allowed");
            $<str>$ = "0";
        } else {
            double v1 = atof($1);
            double v2 = atof($3);
            char buf[50];
            sprintf(buf, "%g", v1 / v2);
            $<str>$ = strdup(buf);
        }
    }
    | factor { $<str>$ = $1; }
    ;

factor:
    ID {
        check_declaration($1, @1.first_line, @1.first_column);
        const char* val = get_symbol_value($1);
        $<str>$ = val ? strdup(val) : strdup("0");
    }
    | NUM_INT { $<str>$ = $1; }
    | NUM_FLOAT { $<str>$ = $1; }
    | LPAREN expr RPAREN { $<str>$ = $2; }
    ;

%%

void yyerror(const char *s) {
    report_error("Syntax", yylloc.first_line, yylloc.first_column, s);
}
