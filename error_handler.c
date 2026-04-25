#include "error_handler.h"
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

char* current_filename = NULL;
int has_errors = 0;

void print_error_line(int line, int col) {
    if (!current_filename) return;
    FILE *f = fopen(current_filename, "r");
    if (!f) return;
    
    char buf[1024];
    int cur = 1;
    while(fgets(buf, sizeof(buf), f)) {
        if(cur == line) {
            printf("%s", buf);
            if(buf[strlen(buf)-1] != '\n') printf("\n");
            
            // Print the pointer
            for(int i = 1; i < col; i++) {
                if (buf[i-1] == '\t') printf("\t");
                else printf(" ");
            }
            printf("^\n");
            break;
        }
        cur++;
    }
    fclose(f);
}

void report_error(const char* type, int line, int col, const char* message) {
    has_errors = 1;
    printf("\nError (%s) at line %d, column %d: %s\n", type, line, col, message);
    print_error_line(line, col);
}
