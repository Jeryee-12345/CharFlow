#ifndef TERMINAL_H
#define TERMINAL_H
#include <stdint.h>
#define TERM_COLS 80
#define TERM_ROWS 30
/* Implemented by platform or test harness. */
void terminal_write_cell(unsigned index, uint8_t value);
void terminal_update_cursor(unsigned col, unsigned row);
void terminal_init(void);
void terminal_put(uint8_t c);
/* Pos + Enter, then editable (x,y) + Enter; 1-based column,row.
 * Successful Pos commit clears from the destination cell through screen end.
 * Legacy ANSI CUP/HVP is also accepted, without clearing. */
void terminal_feed(uint8_t c);
int terminal_set_cursor(unsigned col, unsigned row);
#endif
