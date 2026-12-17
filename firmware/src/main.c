#include "platform.h"
#include "terminal.h"
#include "uart.h"
#include "config.h"
void terminal_write_cell(unsigned index, uint8_t value) { TEXT_INDEX=index; TEXT_DATA=value; }
void terminal_update_cursor(unsigned col, unsigned row) {
 TEXT_CURSOR_INDEX = row * TERM_COLS + col;
 TEXT_CURSOR_CTRL = 3u; /* enabled, blinking */
}
static void print(const char *s) { while (*s) terminal_put((uint8_t)*s++); }
int main(void) {
 uint8_t c;
 terminal_init(); print(MEMBER_LINE_1); terminal_put('\r'); terminal_put('\n');
 print(MEMBER_LINE_2); terminal_put('\r'); terminal_put('\n');
 for (;;) { if (uart_get(&c)) terminal_feed(c); }
}
