#include <stdio.h>
#include <stdlib.h>
#include "error_handler.h"

extern FILE *yyin;
extern int yyparse();
extern int has_errors;
extern char* current_filename;

int main(int argc, char **argv) {
    if(argc > 1) {
        current_filename = argv[1];
        yyin = fopen(argv[1], "r");
        if(!yyin) {
            printf("Error opening file: %s\n", argv[1]);
            return 1;
        }
    } else {
        printf("Usage: %s <source_file>\n", argv[0]);
        return 1;
    }

    printf("Compiling %s...\n", current_filename);
    
    // Begin parsing
    yyparse();

    if (!has_errors) {
        printf("\nCompilation successful!\n");
    } else {
        printf("\nCompilation failed with errors.\n");
    }

    fclose(yyin);
    return 0;
}

// Ensure Flex gets yywrap correctly for a single file context
int yywrap() {
    return 1;
}
