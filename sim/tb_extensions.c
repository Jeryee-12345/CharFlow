#include "terminal.h"
#include <assert.h>
#include <stdio.h>

static uint8_t screen[TERM_COLS * TERM_ROWS];
void terminal_update_cursor(unsigned col, unsigned row) { assert(col<80 && row<30); }
void terminal_write_cell(unsigned index, uint8_t value) {
    assert(index < sizeof screen);
    screen[index] = value;
}
static void feed(const char *s) { while (*s) terminal_feed((uint8_t)*s++); }

int main(void) {
    unsigned r, c;
    terminal_init();
    feed("Pos\r\n(4,3)\r\nZ");
    assert(screen[2 * TERM_COLS + 3] == 'Z');
    feed("\033[31;81HQ");
    assert(screen[2 * TERM_COLS + 4] == 'Q');
    puts("PASS: serial coordinate command and out-of-range position");

    terminal_init();
    feed("\033[2;80HAB");
    assert(screen[1 * TERM_COLS + 79] == 'A');
    assert(screen[2 * TERM_COLS] == 'B');
    puts("PASS: automatic wrap at right edge");

    terminal_init();
    feed("\033[4;5HAB\rC");
    assert(screen[3 * TERM_COLS] == 'C');
    assert(screen[3 * TERM_COLS + 4] == 'A' && screen[3 * TERM_COLS + 5] == 'B');
    puts("PASS: carriage return moves to start of same row");

    terminal_init();
    feed("\033[5;3HAB\bC");
    assert(screen[4 * TERM_COLS + 2] == 'A' && screen[4 * TERM_COLS + 3] == 'C');
    feed("\b");
    assert(screen[4 * TERM_COLS + 3] == ' ');
    puts("PASS: backspace erases and permits replacement");

    terminal_init();
    for (r = 0; r < TERM_ROWS; ++r) {
        assert(terminal_set_cursor(0, r));
        for (c = 0; c < TERM_COLS - 1; ++c) terminal_feed((uint8_t)('A' + r % 26));
    }
    feed("\033[30;1H\n");
    for (r = 0; r < TERM_ROWS - 1; ++r) {
        for (c = 0; c < TERM_COLS - 1; ++c)
            assert(screen[r * TERM_COLS + c] == (uint8_t)('A' + (r + 1) % 26));
        assert(screen[r * TERM_COLS + 79] == ' ');
    }
    for (c = 0; c < TERM_COLS; ++c) assert(screen[29 * TERM_COLS + c] == ' ');
    feed("Z");
    assert(screen[29 * TERM_COLS] == 'Z');
    puts("PASS: full-screen scroll shifts all rows and clears last row");
    return 0;
}
