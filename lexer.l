%{
#include <stdio.h>
#include <string.h>
#include "parser.tab.h"
#include "error_handler.h"

int column = 1;

#define YY_USER_ACTION { \
    yylloc.first_line = yylineno; \
    yylloc.first_column = column; \
    column += yyleng; \
}

%}

%option yylineno
%option noyywrap

%%

[ \t]+          { /* ignore whitespace */ }
\r\n            { column = 1; }
\n              { column = 1; }

"int"           { return INT; }
"float"         { return FLOAT; }
"return"        { return RETURN; }
"main"          { return MAIN; }

[0-9]+\.[0-9]+  { yylval.str = strdup(yytext); return NUM_FLOAT; }
[0-9]+          { yylval.str = strdup(yytext); return NUM_INT; }

[a-zA-Z_][a-zA-Z0-9_]* { yylval.str = strdup(yytext); return ID; }

"+"             { return PLUS; }
"-"             { return MINUS; }
"*"             { return MUL; }
"/"             { return DIV; }
"="             { return ASSIGN; }

";"             { return SEMI; }
","             { return COMMA; }
"("             { return LPAREN; }
")"             { return RPAREN; }
"{"             { return LBRACE; }
"}"             { return RBRACE; }

.               { 
                    char msg[100];
                    sprintf(msg, "Unrecognized character: '%s'", yytext);
                    report_error("Lexical", yylineno, column - yyleng, msg); 
                }

%%
