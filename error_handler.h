#ifndef ERROR_HANDLER_H
#define ERROR_HANDLER_H

extern char* current_filename;
extern int has_errors;

void report_error(const char* type, int line, int col, const char* message);
void print_error_line(int line, int col);

#endif
