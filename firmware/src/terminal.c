#include "terminal.h"
static uint8_t cells[TERM_COLS * TERM_ROWS];
static unsigned col, row;
static unsigned parser_state, arg_row, arg_col, digits;
static int invalid;
static uint8_t xy_buffer[32];
static unsigned xy_length, coordinate_mode, swallow_lf;
static uint8_t command[3];
static unsigned command_length;
static void write_cell(unsigned index, uint8_t c) {
    cells[index] = c;
    terminal_write_cell(index, c);
}
static void scroll(void) {
    unsigned i;
    for (i = 0; i < TERM_COLS * (TERM_ROWS - 1); ++i)
        write_cell(i, cells[i + TERM_COLS]);
    for (; i < TERM_COLS * TERM_ROWS; ++i) write_cell(i, ' ');
}
static void next_row(void) {
    if (row + 1 < TERM_ROWS) ++row;
    else scroll();
}
void terminal_init(void) {
    unsigned i;
    col = row = 0;
    parser_state = arg_row = arg_col = digits = 0; invalid = 0;
    xy_length = coordinate_mode = swallow_lf = command_length = 0;
    for (i = 0; i < TERM_COLS * TERM_ROWS; ++i) write_cell(i, ' ');
    terminal_update_cursor(col, row);
}
int terminal_set_cursor(unsigned x, unsigned y) {
    if (x >= TERM_COLS || y >= TERM_ROWS) return 0;
    col = x; row = y; command_length = 0;
    terminal_update_cursor(col, row);
    return 1;
}
void terminal_put(uint8_t c) {
    if (c == '\r') col = 0;
    else if (c == '\n') next_row();
    else if (c == 8 || c == 127) {
        if (col) --col;
        else if (row) {
            --row;
            col = TERM_COLS;
            while (col && cells[row * TERM_COLS + col - 1] == ' ') --col;
            if (col == TERM_COLS) {
                /* A full row has no in-grid cell to its right. */
                --col;
                write_cell(row * TERM_COLS + col, ' ');
            }
            terminal_update_cursor(col, row);
            return;
        }
        else return;
        write_cell(row * TERM_COLS + col, ' ');
    } else if (c >= 32 && c <= 126) {
        write_cell(row * TERM_COLS + col, c);
        if (++col == TERM_COLS) { col = 0; next_row(); }
    } else return;
    terminal_update_cursor(col, row);
}

static void print(const char *s) {
    while (*s) terminal_put((uint8_t)*s++);
}
static void clear_after_cursor(void) {
    /* Update both the software mirror and display RAM; keep cursor fixed. */
    for (unsigned i = row * TERM_COLS + col; i < TERM_COLS * TERM_ROWS; ++i)
        write_cell(i, ' ');
}
static void prompt(void) {
    print("\r\nPlease enter coordinates (x,y): ");
    xy_length = 0;
}

/* 0 = valid prefix, 1 = literal text, 2 = complete numeric (x,y).
 * Reparse at most 32 buffered bytes; arithmetic is bounded to three digits. */
static int parse_xy(unsigned *x, unsigned *y) {
    if (!xy_length || xy_buffer[0] != '(') return 1;
    unsigned i = 1;
    for (unsigned arg = 0; arg < 2; ++arg) {
        while (i < xy_length && xy_buffer[i] == ' ') ++i;
        if (i == xy_length) return 0;
        if (xy_buffer[i] < '0' || xy_buffer[i] > '9') return 1;
        unsigned value = 0, count = 0;
        while (i < xy_length && xy_buffer[i] >= '0' && xy_buffer[i] <= '9') {
            if (++count > 3) return 1;
            value = value * 10 + xy_buffer[i++] - '0';
        }
        if (arg == 0) *x = value; else *y = value;
        while (i < xy_length && xy_buffer[i] == ' ') ++i;
        if (i == xy_length) return 0;
        if (xy_buffer[i++] != (arg == 0 ? ',' : ')')) return 1;
    }
    return i == xy_length ? 2 : 1;
}

static void feed_text(uint8_t c) {
    if (coordinate_mode) {
        if (c == '\r' || c == '\n') {
            unsigned x = 0, y = 0;
            swallow_lf = c == '\r';
            if (parse_xy(&x, &y) == 2 && x && x <= TERM_COLS && y && y <= TERM_ROWS) {
                coordinate_mode = 0;
                xy_length = 0;
                terminal_set_cursor(x - 1, y - 1);
                clear_after_cursor();
            } else {
                print("\r\nInvalid coordinates. Use x=1..80, y=1..30.");
                prompt();
            }
        } else if (c == 8 || c == 127) {
            if (xy_length) { --xy_length; terminal_put(c); }
        } else if (c >= 32 && c <= 126 && xy_length < sizeof xy_buffer) {
            xy_buffer[xy_length++] = c;
            terminal_put(c);
        }
        return;
    }
    if (c == '\r' || c == '\n') {
        int pos = command_length == 3 &&
            (command[0] == 'P' || command[0] == 'p') &&
            (command[1] == 'O' || command[1] == 'o') &&
            (command[2] == 'S' || command[2] == 's');
        command_length = 0;
        if (pos) {
            coordinate_mode = 1;
            swallow_lf = c == '\r';
            prompt();
        } else terminal_put(c);
    } else {
        if (c == 8 || c == 127) {
            if (command_length) --command_length;
        } else if (c >= 32 && c <= 126) {
            if (command_length < sizeof command) command[command_length] = c;
            /* Saturate well beyond a display row; never wrap into a false Pos. */
            if (command_length < 65535) ++command_length;
        }
        terminal_put(c);
    }
}

/* Bounded ANSI CUP/HVP parser. A lone ESC can be cancelled by another ESC;
 * retained for compatibility alongside the interactive Pos command. */
void terminal_feed(uint8_t c) {
    if (swallow_lf) { swallow_lf = 0; if (c == '\n') return; }
    if (coordinate_mode) { feed_text(c); return; }
    if (c == 27) { command_length = 0; parser_state = 1; arg_row = arg_col = digits = 0; invalid = 0; return; }
    if (!parser_state) { feed_text(c); return; }
    if (parser_state == 1) {
        parser_state = (c == '[') ? 2 : 0;
        return;
    }
    if (c >= '0' && c <= '9') {
        unsigned *arg = parser_state == 2 ? &arg_row : &arg_col;
        if (digits < 4) ++digits;
        if (digits > 3) invalid = 1;
        if (!invalid) *arg = *arg * 10 + c - '0';
        return;
    }
    if (c == ';') {
        if (parser_state != 2) invalid = 1;
        parser_state = 3; digits = 0; return;
    }
    if (c >= 0x40 && c <= 0x7e) {
        if (!invalid && (c == 'H' || c == 'f')) {
            unsigned r = arg_row ? arg_row : 1;
            unsigned x = arg_col ? arg_col : 1;
            terminal_set_cursor(x - 1, r - 1);
        }
        parser_state = 0;
    } else invalid = 1;
}
