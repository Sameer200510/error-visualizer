#ifndef SYMBOL_TABLE_H
#define SYMBOL_TABLE_H

void insert_symbol(const char* name, const char* type, int initialized, int line, int col);
void check_declaration(const char* name, int line, int col);
void set_initialized(const char* name);
void update_symbol_value(const char* name, const char* value);
const char* get_symbol_value(const char* name);

#endif
