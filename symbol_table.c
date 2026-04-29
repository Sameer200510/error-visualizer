#include "symbol_table.h"
#include "error_handler.h"
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

#define MAX_SYMBOLS 1000

typedef struct {
    char name[50];
    char type[20];
    int initialized;
    int line_decl;
    char value[50];
} Symbol;

Symbol sym_table[MAX_SYMBOLS];
int sym_count = 0;

int lookup_symbol(const char* name) {
    for(int i = 0; i < sym_count; i++) {
        if(strcmp(sym_table[i].name, name) == 0) {
            return i;
        }
    }
    return -1;
}

void insert_symbol(const char* name, const char* type, int initialized, int line, int col) {
    if(lookup_symbol(name) != -1) {
        char msg[100];
        sprintf(msg, "Duplicate declaration of variable '%s'", name);
        report_error("Semantic", line, col, msg);
        return;
    }
    if(sym_count < MAX_SYMBOLS) {
        strcpy(sym_table[sym_count].name, name);
        strcpy(sym_table[sym_count].type, type);
        sym_table[sym_count].initialized = initialized;
        sym_table[sym_count].line_decl = line;
        strcpy(sym_table[sym_count].value, "0"); // Default value
        sym_count++;
    }
}

void check_declaration(const char* name, int line, int col) {
    if(lookup_symbol(name) == -1) {
        char msg[100];
        sprintf(msg, "Undeclared variable '%s'", name);
        report_error("Semantic", line, col, msg);
    }
}

void set_initialized(const char* name) {
    int idx = lookup_symbol(name);
    if(idx != -1) {
        sym_table[idx].initialized = 1;
    }
}

void update_symbol_value(const char* name, const char* value) {
    int idx = lookup_symbol(name);
    if(idx != -1 && value != NULL) {
        strncpy(sym_table[idx].value, value, 49);
        sym_table[idx].value[49] = '\0';
        sym_table[idx].initialized = 1;
    }
}

const char* get_symbol_value(const char* name) {
    int idx = lookup_symbol(name);
    if(idx != -1) {
        return sym_table[idx].value;
    }
    return NULL;
}
