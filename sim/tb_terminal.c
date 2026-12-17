#include "terminal.h"
#include <assert.h>
#include <stdio.h>
static unsigned char screen[TERM_COLS*TERM_ROWS];
void terminal_write_cell(unsigned i, uint8_t c) { assert(i < sizeof screen); screen[i]=c; }
void terminal_update_cursor(unsigned col, unsigned row) { assert(col<80 && row<30); }
int main(void) {
 terminal_init(); terminal_put('A'); terminal_put('B'); terminal_put(8); assert(screen[0]=='A' && screen[1]==' ');
 terminal_put('\r'); terminal_put('\n'); terminal_put('C'); assert(screen[80]=='C');
 assert(!terminal_set_cursor(80,0)); assert(terminal_set_cursor(79,28));
 terminal_put('X'); terminal_put('Y'); assert(screen[28*80+79]=='X' && screen[29*80]=='Y');
 assert(terminal_set_cursor(0,29)); terminal_put('\n'); assert(screen[28*80]=='Y' && screen[29*80]==' ');
 terminal_init();
 terminal_feed('['); assert(screen[0]=='[');
 const unsigned char command[]="\033[2;3H@";
 for(unsigned i=0; i<sizeof command-1; ++i) terminal_feed(command[i]);
 assert(screen[82]=='@');
 const unsigned char bad[]="\033[999;999H!";
 for(unsigned i=0; i<sizeof bad-1; ++i) terminal_feed(bad[i]);
 assert(screen[83]=='!');
 const unsigned char home[]="\033[H#";
 for(unsigned i=0; i<sizeof home-1; ++i) terminal_feed(home[i]);
 assert(screen[0]=='#');
 puts("PASS: terminal cursor, editing and scroll"); return 0;
}
